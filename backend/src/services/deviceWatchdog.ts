import { prisma } from '../config/database';
import { WebsocketServerManager } from '../websocket/websocketServer';
import { PushService } from './pushService';
import { Logger } from '../utils/logger';

export class DeviceWatchdog {
  private static instance: DeviceWatchdog | null = null;
  private intervalTimer: NodeJS.Timeout | null = null;
  private isChecking = false;

  public static getInstance(): DeviceWatchdog {
    if (!DeviceWatchdog.instance) {
      DeviceWatchdog.instance = new DeviceWatchdog();
    }
    return DeviceWatchdog.instance;
  }

  /**
   * Start the periodic 60-second watchdog timer.
   */
  public start(intervalMs = 60000): void {
    if (this.intervalTimer) return;

    this.intervalTimer = setInterval(() => {
      this.checkSilentDevices().catch((err) => {
        Logger.error('[DeviceWatchdog] Error during silent-device sweep:', { error: err });
      });
    }, intervalMs);

    // Unref timer so it does not block graceful process termination
    this.intervalTimer.unref();
    Logger.info(`[DeviceWatchdog] Started silent-device watchdog (interval: ${intervalMs}ms)`);
  }

  /**
   * Stop the watchdog timer.
   */
  public stop(): void {
    if (this.intervalTimer) {
      clearInterval(this.intervalTimer);
      this.intervalTimer = null;
      Logger.info('[DeviceWatchdog] Stopped silent-device watchdog');
    }
  }

  /**
   * Sweep for silent devices whose lastSeen is older than 3 minutes.
   * Uses atomic updateMany to ensure only the winning process triggers alerts.
   * Returns count of devices transitioned from ONLINE to OFFLINE.
   */
  public async checkSilentDevices(): Promise<number> {
    if (this.isChecking) return 0;
    this.isChecking = true;

    try {
      const threeMinutesAgo = new Date(Date.now() - 3 * 60 * 1000);

      // 1. Find candidate devices that are currently ONLINE but silent > 3 mins
      const silentCandidates = await prisma.device.findMany({
        where: {
          status: 'ONLINE',
          lastSeen: { lt: threeMinutesAgo },
        },
        include: {
          assignments: {
            include: {
              baby: true,
            },
          },
        },
      });

      if (silentCandidates.length === 0) {
        return 0;
      }

      let transitionedCount = 0;
      const wsManager = WebsocketServerManager.getInstance();
      const pushService = PushService.getInstance();

      for (const candidate of silentCandidates) {
        // 2. Atomically transition ONLINE -> OFFLINE with exact same conditions
        const updateResult = await prisma.device.updateMany({
          where: {
            deviceId: candidate.deviceId,
            status: 'ONLINE',
            lastSeen: { lt: threeMinutesAgo },
          },
          data: {
            status: 'OFFLINE',
          },
        });

        // 3. Only the process that successfully changes the device triggers alerts
        if (updateResult.count === 0) {
          continue;
        }

        transitionedCount++;
        Logger.warn(`[DeviceWatchdog] Device "${candidate.deviceId}" went silent (lastSeen < 3m ago). Transitioned to OFFLINE.`);

        // 4. For each assigned baby, create alert, broadcast, and push notify
        for (const assignment of candidate.assignments) {
          if (!assignment.baby || assignment.baby.deletedAt !== null) {
            continue;
          }

          const babyId = assignment.babyId;
          const deviceName = candidate.deviceName || candidate.deviceId;

          // Prevent duplicate alerts: check if active unacknowledged device_offline alert already exists
          const existingAlert = await prisma.alert.findFirst({
            where: {
              deviceId: candidate.deviceId,
              babyId,
              type: 'device_offline',
              acknowledged: false,
            },
          });

          if (existingAlert) {
            // Already alerted for this offline outage; skip duplicate alert
            continue;
          }

          const alertMessage = `Your baby monitor "${deviceName}" has gone offline. Please check that the cradle is plugged into power and your home Wi-Fi network is active.`;

          const alert = await prisma.alert.create({
            data: {
              deviceId: candidate.deviceId,
              babyId,
              severity: 'danger',
              type: 'device_offline',
              message: alertMessage,
              value: 0,
              thresholdLimit: 0,
            },
          });

          // Broadcast alert over socket
          wsManager.broadcastAlert(babyId, alert);

          // Broadcast updated device status over socket
          wsManager.broadcastDeviceStatus(babyId, candidate.deviceId, 'OFFLINE');

          // Send push notification to parents and caregivers
          try {
            await pushService.notifyBaby(babyId, {
              title: '⚠️ Baby Monitor Offline',
              message: alertMessage,
              severity: 'danger',
              type: 'device_offline',
              deviceId: candidate.deviceId,
              alertId: alert.id,
            });
          } catch (pushErr) {
            Logger.error('[DeviceWatchdog] Push notification error:', { error: pushErr });
          }
        }
      }

      return transitionedCount;
    } finally {
      this.isChecking = false;
    }
  }
}
