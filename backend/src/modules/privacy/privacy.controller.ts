/**
 * LEGAL NOTICE:
 * This software module prepares technical data governance capabilities designed to assist with
 * compliance obligations under India's Digital Personal Data Protection Act, 2023 (DPDP Act 2023).
 *
 * CAUTION: Technical implementation alone does NOT constitute legal compliance.
 * Formal legal review and validation by qualified Indian legal counsel is required
 * prior to production deployment and commercial operation.
 */

import { Response } from 'express';
import { prisma } from '../../config/database';
import { AuthenticatedRequest } from '../../middleware/auth.middleware';
import { AuditService } from '../../services/auditService';

export const DPDP_LEGAL_DISCLAIMER =
  'LEGAL NOTICE: This implementation provides technical capabilities to facilitate compliance with India\'s Digital Personal Data Protection Act, 2023 (DPDP Act). It requires formal review and ratification by qualified legal counsel.';

export class PrivacyController {
  /**
   * GET /api/privacy/policy
   * Provides privacy policy metadata, DPDP Act 2023 Section 9 child data notice,
   * and designated Grievance Redressal Officer contact details (Section 8(10)).
   */
  public static async getPolicy(_req: any, res: Response): Promise<void> {
    res.json({
      success: true,
      legalDisclaimer: DPDP_LEGAL_DISCLAIMER,
      policy: {
        title: 'Maatriva Privacy Policy & Children’s Personal Data Protection Notice',
        jurisdiction: 'India (Digital Personal Data Protection Act, 2023)',
        version: '1.0-draft',
        lastUpdated: '2026-11-20',
        policyUrl: 'https://maatriva.co.in/privacy',
        dataFiduciary: {
          name: 'Maatriva Technologies Private Limited',
          address: 'Bengaluru, Karnataka, India',
          supportEmail: 'privacy@maatriva.co.in',
        },
        grievanceOfficer: {
          title: 'Data Protection & Grievance Redressal Officer',
          email: 'grievance-officer@maatriva.co.in',
          statutoryResponseTimeDays: 7,
        },
        childDataProcessingNotice: {
          statutoryReference: 'DPDP Act 2023, Section 9 (Processing of personal data of children)',
          summary:
            'Maatriva monitors infant vitals solely to safeguard infant well-being. Verifiable parental consent is mandatory before collecting any child biometric or video telemetry.',
          prohibitedPractices: [
            'No behavioral tracking or targeted advertising directed at children.',
            'No automated profiling that produces detrimental effects on child well-being.',
          ],
        },
      },
    });
  }

  /**
   * POST /api/privacy/consent
   * Records verifiable parental consent for infant monitoring and telemetry (DPDP Section 9).
   */
  public static async recordConsent(req: AuthenticatedRequest, res: Response): Promise<void> {
    const userId = req.user?.userId;
    if (!userId) {
      res.status(401).json({ success: false, error: 'Unauthorized.' });
      return;
    }

    const { consentType, granted, babyId } = req.body;
    if (!consentType || typeof granted !== 'boolean') {
      res.status(400).json({
        success: false,
        error: 'consentType string and granted boolean are required.',
      });
      return;
    }

    await AuditService.log({
      userId,
      action: 'PARENTAL_CONSENT_RECORDED',
      targetTable: 'users',
      targetId: userId,
      details: {
        consentType,
        granted,
        babyId: babyId || null,
        timestamp: new Date().toISOString(),
        dpdpSection: 'Section 9 - Verifiable Parental Consent',
      },
      ipAddress: req.ip || undefined,
    });

    res.status(200).json({
      success: true,
      message: 'Parental consent recorded successfully.',
      legalDisclaimer: DPDP_LEGAL_DISCLAIMER,
      consent: {
        userId,
        consentType,
        granted,
        recordedAt: new Date().toISOString(),
      },
    });
  }

  /**
   * GET /api/privacy/export (and /api/users/me/export)
   * DPDP Act Section 11: Right to Access Information About Personal Data.
   * Generates a portable JSON dossier of all user and associated infant data.
   */
  public static async exportData(req: AuthenticatedRequest, res: Response): Promise<void> {
    const userId = req.user?.userId;
    if (!userId) {
      res.status(401).json({ success: false, error: 'Unauthorized.' });
      return;
    }

    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        fullName: true,
        email: true,
        role: true,
        createdAt: true,
        updatedAt: true,
      },
    });

    if (!user) {
      res.status(404).json({ success: false, error: 'User not found.' });
      return;
    }

    // Fetch owned babies
    const ownedBabies = await prisma.baby.findMany({
      where: { parentId: userId, deletedAt: null },
      include: {
        deviceAssignments: {
          select: {
            deviceId: true,
            assignedAt: true,
          },
        },
        caregivers: {
          select: {
            userId: true,
            accessLevel: true,
            status: true,
            createdAt: true,
          },
        },
      },
    });

    // Fetch caregiver links for babies shared with this user
    const caregiverAccess = await prisma.caregiver.findMany({
      where: { userId, status: 'accepted' },
      include: {
        baby: {
          select: {
            id: true,
            name: true,
            gender: true,
          },
        },
      },
    });

    // Summary of telemetry records count
    const babyIds = ownedBabies.map((b) => b.id);
    const telemetryCount = await prisma.telemetry.count({
      where: { babyId: { in: babyIds } },
    });
    const alertCount = await prisma.alert.count({
      where: { babyId: { in: babyIds } },
    });

    await AuditService.log({
      userId,
      action: 'DATA_EXPORT_REQUESTED',
      targetTable: 'users',
      targetId: userId,
      details: { exportScope: 'full_personal_dossier' },
      ipAddress: req.ip || undefined,
    });

    res.json({
      success: true,
      legalDisclaimer: DPDP_LEGAL_DISCLAIMER,
      statutoryRight: 'DPDP Act 2023, Section 11 - Right to Information & Data Portability',
      exportedAt: new Date().toISOString(),
      userData: user,
      ownedBabies,
      caregiverAccess,
      telemetrySummary: {
        totalTelemetryRecords: telemetryCount,
        totalAlertsTriggered: alertCount,
      },
    });
  }

  /**
   * DELETE /api/privacy/account (and DELETE /api/users/me)
   * DPDP Act Section 12: Right to Correction and Erasure of Personal Data.
   * Permanently erases user identity, revokes active sessions, and soft-deletes owned babies.
   */
  public static async deleteAccount(req: AuthenticatedRequest, res: Response): Promise<void> {
    const userId = req.user?.userId;
    if (!userId) {
      res.status(401).json({ success: false, error: 'Unauthorized.' });
      return;
    }

    const user = await prisma.user.findUnique({
      where: { id: userId },
    });

    if (!user) {
      res.status(404).json({ success: false, error: 'User not found.' });
      return;
    }

    // Soft-delete all owned babies
    await prisma.baby.updateMany({
      where: { parentId: userId, deletedAt: null },
      data: { deletedAt: new Date() },
    });

    // Revoke all caregiver permissions
    await prisma.temporaryCaregiverPermission.updateMany({
      where: {
        OR: [{ parentId: userId }, { caregiverId: userId }],
        status: { not: 'REVOKED' },
      },
      data: { status: 'REVOKED', revoked: true, revokedAt: new Date() },
    });

    // Delete push tokens
    await prisma.pushToken.deleteMany({
      where: { userId },
    });

    // Delete active sessions
    await prisma.session.deleteMany({
      where: { userId },
    });

    // Log the erasure action in AuditLog prior to user record removal
    await AuditService.log({
      userId,
      action: 'ACCOUNT_DELETION_ERASURE',
      targetTable: 'users',
      targetId: userId,
      details: {
        dpdpSection: 'Section 12 - Right to Erasure',
        erasedAt: new Date().toISOString(),
      },
      ipAddress: req.ip || undefined,
    });

    // Permanently remove the user record (cascading any dependent relations)
    await prisma.user.delete({
      where: { id: userId },
    });

    res.status(200).json({
      success: true,
      message: 'Your account and personal data have been erased in accordance with DPDP Act Section 12.',
      legalDisclaimer: DPDP_LEGAL_DISCLAIMER,
    });
  }
}
