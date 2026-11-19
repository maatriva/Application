import { getApps, initializeApp, cert, App } from 'firebase-admin/app';
import { getMessaging, MulticastMessage, Messaging } from 'firebase-admin/messaging';
import { prisma } from '../config/database';
import { Logger } from '../utils/logger';

export interface PushNotificationPayload {
  title: string;
  message: string;
  severity?: string;
  type?: string;
  deviceId?: string;
  alertId?: string;
  data?: Record<string, string>;
}

export class PushService {
  private static instance: PushService | null = null;
  private app: App | null = null;
  private messaging: Messaging | null = null;
  private isInitialized = false;
  private hasLoggedMissingConfig = false;

  public static getInstance(): PushService {
    if (!PushService.instance) {
      PushService.instance = new PushService();
    }
    return PushService.instance;
  }

  constructor() {
    this.initializeFirebase();
  }

  /**
   * Safe Firebase Admin SDK Initialization.
   * Supports raw JSON string or base64-encoded JSON from FIREBASE_SERVICE_ACCOUNT_JSON.
   * If unset or invalid, gracefully defaults to no-op without crashing the server.
   */
  private initializeFirebase(): void {
    const rawConfig = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;

    if (!rawConfig || rawConfig.trim() === '') {
      if (!this.hasLoggedMissingConfig) {
        Logger.info('[PushService] FIREBASE_SERVICE_ACCOUNT_JSON is not configured. Push notifications are disabled (safe no-op).');
        this.hasLoggedMissingConfig = true;
      }
      this.isInitialized = false;
      return;
    }

    try {
      let parsedCredentials: any;
      const trimmed = rawConfig.trim();

      if (trimmed.startsWith('{')) {
        parsedCredentials = JSON.parse(trimmed);
      } else {
        const decoded = Buffer.from(trimmed, 'base64').toString('utf8');
        parsedCredentials = JSON.parse(decoded);
      }

      if (!getApps().length) {
        this.app = initializeApp({
          credential: cert(parsedCredentials),
        });
      } else {
        this.app = getApps()[0];
      }

      this.messaging = getMessaging(this.app);
      this.isInitialized = true;
      Logger.info('[PushService] Firebase Admin SDK initialized successfully.');
    } catch (err: any) {
      this.isInitialized = false;
      if (!this.hasLoggedMissingConfig) {
        Logger.warn('[PushService] Failed to initialize Firebase Admin SDK. Push notifications will safely no-op.', {
          error: err.message,
        });
        this.hasLoggedMissingConfig = true;
      }
    }
  }

  /**
   * Helper to check initialization state (useful for tests and telemetry).
   */
  public isConfigured(): boolean {
    return this.isInitialized;
  }

  /**
   * Resolve all authorized user IDs for a baby profile who should receive push notifications.
   * - Baby owner (parent)
   * - Accepted permanent caregivers
   * - Active temporary caregivers with canReceiveAlerts permission enabled
   */
  public async resolveRecipients(babyId: string): Promise<string[]> {
    const recipientIds = new Set<string>();

    try {
      // 1. Resolve Baby Owner (Parent)
      const baby = await prisma.baby.findUnique({
        where: { id: babyId },
        select: { parentId: true, deletedAt: true },
      });

      if (!baby || baby.deletedAt !== null) {
        return [];
      }
      recipientIds.add(baby.parentId);

      // 2. Resolve Accepted Caregivers
      const permanentCaregivers = await prisma.caregiver.findMany({
        where: {
          babyId,
          status: 'accepted',
        },
        select: { userId: true },
      });
      for (const cg of permanentCaregivers) {
        recipientIds.add(cg.userId);
      }

      // 3. Resolve Active Temporary Caregivers with canReceiveAlerts = true
      const now = new Date();
      const activeTemporary = await (prisma as any).temporaryCaregiverPermission.findMany({
        where: {
          babyId,
          status: 'ACTIVE',
          revoked: false,
          expiresAt: { gt: now },
          canReceiveAlerts: true,
        },
        select: { caregiverId: true },
      });
      for (const temp of activeTemporary) {
        if (temp.caregiverId) {
          recipientIds.add(temp.caregiverId);
        }
      }
    } catch (err) {
      Logger.error('[PushService] Error resolving push recipients:', { error: err, babyId });
    }

    return Array.from(recipientIds);
  }

  /**
   * Send push notification to all authorized users for a baby profile.
   * Uses FCM sendEachForMulticast with Android high-priority channel and iOS time-sensitive interruption.
   * Automatically strips dead/unregistered tokens.
   */
  public async notifyBaby(babyId: string, payload: PushNotificationPayload): Promise<{ sentCount: number; failedCount: number }> {
    const recipients = await this.resolveRecipients(babyId);

    if (recipients.length === 0) {
      return { sentCount: 0, failedCount: 0 };
    }

    // Always record in NotificationHistory for each recipient
    for (const userId of recipients) {
      try {
        await prisma.notificationHistory.create({
          data: {
            userId,
            alertId: payload.alertId || null,
            title: payload.title,
            message: payload.message,
            status: this.isInitialized ? 'sent' : 'delivered_mock',
          },
        });
      } catch (histErr) {
        Logger.error('[PushService] Failed to record notification history:', { error: histErr, userId });
      }
    }

    // If Firebase is not configured, safe no-op
    if (!this.isInitialized) {
      return { sentCount: 0, failedCount: 0 };
    }

    // Fetch FCM push tokens for all recipients
    const tokenRecords = await prisma.pushToken.findMany({
      where: {
        userId: { in: recipients },
      },
    });

    if (tokenRecords.length === 0) {
      return { sentCount: 0, failedCount: 0 };
    }

    const tokens = tokenRecords.map((t) => t.token);
    const isEmergency =
      payload.severity === 'emergency' || payload.severity === 'danger' || payload.severity === 'HIGH';

    const multicastMessage: MulticastMessage = {
      tokens,
      notification: {
        title: payload.title,
        body: payload.message,
      },
      data: {
        babyId,
        deviceId: payload.deviceId || '',
        alertId: payload.alertId || '',
        severity: payload.severity || 'warning',
        type: payload.type || 'alert',
        ...(payload.data || {}),
      },
      android: {
        priority: 'high',
        notification: {
          channelId: 'maatriva_emergency_channel',
          priority: 'high',
          defaultSound: true,
          defaultVibrateTimings: true,
        },
      },
      apns: {
        headers: {
          'apns-priority': '10',
        },
        payload: {
          aps: {
            sound: 'default',
            ...(isEmergency && {
              'interruption-level': 'time-sensitive',
            }),
          },
        },
      },
    };

    try {
      const messagingInstance = this.messaging || getMessaging(this.app!);
      const response = await messagingInstance.sendEachForMulticast(multicastMessage);

      // Dead token cleanup
      const deadTokens: string[] = [];
      response.responses.forEach((resp: any, index: number) => {
        if (!resp.success && resp.error) {
          const errorCode = resp.error.code;
          if (
            errorCode === 'messaging/invalid-registration-token' ||
            errorCode === 'messaging/registration-token-not-registered' ||
            errorCode === 'messaging/invalid-argument'
          ) {
            deadTokens.push(tokens[index]);
          }
        }
      });

      if (deadTokens.length > 0) {
        await prisma.pushToken.deleteMany({
          where: { token: { in: deadTokens } },
        });
        Logger.info(`[PushService] Purged ${deadTokens.length} dead/unregistered FCM push token(s).`);
      }

      return {
        sentCount: response.successCount,
        failedCount: response.failureCount,
      };
    } catch (err: any) {
      Logger.error('[PushService] sendEachForMulticast failed:', { error: err });
      return { sentCount: 0, failedCount: tokens.length };
    }
  }

  /**
   * Helper for tests to prune specific dead tokens.
   */
  public async removeDeadTokens(tokens: string[]): Promise<number> {
    const result = await prisma.pushToken.deleteMany({
      where: { token: { in: tokens } },
    });
    return result.count;
  }
}
