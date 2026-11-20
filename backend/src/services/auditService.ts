import { prisma } from '../config/database';
import { Logger } from '../utils/logger';

export interface AuditLogEntry {
  userId?: string | null;
  action: string;
  targetTable?: string;
  targetId?: string;
  details?: Record<string, any> | string;
  ipAddress?: string;
}

export class AuditService {
  /**
   * Persists an audit log event using the existing Prisma AuditLog model.
   * Catches and logs errors gracefully so audit logging never crashes transactional flows.
   */
  public static async log(entry: AuditLogEntry): Promise<void> {
    try {
      const detailsStr =
        entry.details !== undefined && entry.details !== null
          ? typeof entry.details === 'string'
            ? entry.details
            : JSON.stringify(entry.details)
          : null;

      await prisma.auditLog.create({
        data: {
          userId: entry.userId || null,
          action: entry.action,
          targetTable: entry.targetTable || null,
          targetId: entry.targetId || null,
          details: detailsStr,
          ipAddress: entry.ipAddress || null,
        },
      });
    } catch (err: any) {
      Logger.error('[AuditService] Failed to record audit log:', { error: err.message, action: entry.action });
    }
  }
}
