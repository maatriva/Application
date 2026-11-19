import { Response } from 'express';
import { AuthenticatedRequest } from '../../middleware/auth.middleware';
import { prisma } from '../../config/database';
import { z } from 'zod';

const RegisterPushTokenSchema = z.object({
  token: z.string().min(1, 'Token is required.').max(512, 'Token must not exceed 512 characters.'),
  platform: z.enum(['android', 'ios', 'web'], {
    message: 'Platform must be one of: android, ios, web',
  }),
});

export class NotificationsController {
  /**
   * POST /notifications/token
   * Register or update push notification FCM token for authenticated user.
   * Enforces that each device token belongs strictly to one user at a time.
   */
  public static async registerToken(req: AuthenticatedRequest, res: Response) {
    const userId = req.user?.userId;
    if (!userId) {
      return res.status(401).json({ success: false, error: 'Unauthorized: Authentication required.' });
    }

    const parseResult = RegisterPushTokenSchema.safeParse(req.body);
    if (!parseResult.success) {
      return res.status(400).json({
        success: false,
        error: 'Validation failed.',
        details: parseResult.error.issues.map((i) => i.message),
      });
    }

    const { token, platform } = parseResult.data;

    try {
      // Upsert ensures token uniqueness and reassigns ownership if token was previously tied to another user
      const record = await prisma.pushToken.upsert({
        where: { token },
        update: {
          userId,
          platform,
          updatedAt: new Date(),
        },
        create: {
          userId,
          token,
          platform,
        },
      });

      return res.status(200).json({
        success: true,
        message: 'Push notification token registered successfully.',
        data: {
          id: record.id,
          platform: record.platform,
          updatedAt: record.updatedAt,
        },
      });
    } catch (err: any) {
      return res.status(500).json({
        success: false,
        error: err.message || 'Failed to register push token.',
      });
    }
  }

  /**
   * DELETE /notifications/token
   * Remove push token for authenticated user.
   */
  public static async deleteToken(req: AuthenticatedRequest, res: Response) {
    const userId = req.user?.userId;
    if (!userId) {
      return res.status(401).json({ success: false, error: 'Unauthorized: Authentication required.' });
    }

    const token = (req.body?.token || req.query?.token) as string;
    if (!token || typeof token !== 'string') {
      return res.status(400).json({ success: false, error: 'Token parameter is required.' });
    }

    try {
      const deleteResult = await prisma.pushToken.deleteMany({
        where: {
          token,
          userId,
        },
      });

      return res.status(200).json({
        success: true,
        message: 'Push notification token removed successfully.',
        deletedCount: deleteResult.count,
      });
    } catch (err: any) {
      return res.status(500).json({
        success: false,
        error: err.message || 'Failed to remove push token.',
      });
    }
  }

  /**
   * GET /notifications/history
   * Retrieve notification history for the authenticated user.
   */
  public static async getHistory(req: AuthenticatedRequest, res: Response) {
    const userId = req.user?.userId;
    if (!userId) {
      return res.status(401).json({ success: false, error: 'Unauthorized: Authentication required.' });
    }

    const limit = req.query.limit ? parseInt(req.query.limit as string, 10) : 50;

    try {
      const history = await prisma.notificationHistory.findMany({
        where: { userId },
        orderBy: { sentAt: 'desc' },
        take: Math.min(Math.max(limit, 1), 100),
        include: {
          alert: {
            select: {
              id: true,
              deviceId: true,
              babyId: true,
              severity: true,
              type: true,
              timestamp: true,
            },
          },
        },
      });

      return res.status(200).json({
        success: true,
        data: history,
        total: history.length,
      });
    } catch (err: any) {
      return res.status(500).json({
        success: false,
        error: err.message || 'Failed to fetch notification history.',
      });
    }
  }
}
