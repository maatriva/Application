import { prisma } from '../config/database';

export const UUID_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

export function isValidUuid(id: unknown): boolean {
  if (typeof id !== 'string') return false;
  return UUID_REGEX.test(id.trim());
}

export type BabyCapability = 'telemetry' | 'camera' | 'alerts' | 'music' | string;

/**
 * Resolves access rights for a user to a specific baby and optional capability.
 * Enforces strict baby ownership, admin privileges, accepted permanent caregiver roles,
 * and unexpired, unrevoked active temporary permissions with granular capabilities.
 * 
 * Never falls back to checking if the user simply exists.
 * On any validation failure or internal error, strictly denies access (returns false).
 */
export async function resolveBabyAccess(
  userId: string,
  role: string | undefined | null,
  babyId: string,
  capability?: BabyCapability
): Promise<boolean> {
  try {
    // 1. Validate UUIDs
    if (!isValidUuid(userId) || !isValidUuid(babyId)) {
      return false;
    }

    const cleanUserId = userId.trim();
    const cleanBabyId = babyId.trim();

    // 2. Baby must exist & 3. Baby must not have deletedAt set
    const baby = await prisma.baby.findUnique({
      where: { id: cleanBabyId },
      select: { id: true, parentId: true, deletedAt: true },
    });

    if (!baby || baby.deletedAt !== null) {
      return false;
    }

    // 4. Allow the baby owner/parent
    if (baby.parentId === cleanUserId) {
      return true;
    }

    // 5. Allow ADMIN
    if (typeof role === 'string' && role.trim().toUpperCase() === 'ADMIN') {
      return true;
    }

    // 6. Allow permanent caregivers only when:
    //    - status is accepted
    //    - accessLevel is SECONDARY_PARENT, CO_PARENT, or PERMANENT_CAREGIVER
    // 7. Never allow pending caregivers
    const permanentCaregiver = await prisma.caregiver.findUnique({
      where: {
        babyId_userId: {
          babyId: cleanBabyId,
          userId: cleanUserId,
        },
      },
      select: {
        status: true,
        accessLevel: true,
      },
    });

    if (permanentCaregiver) {
      const status = (permanentCaregiver.status || '').trim().toLowerCase();
      const accessLevel = (permanentCaregiver.accessLevel || '').trim().toUpperCase();
      const allowedLevels = ['SECONDARY_PARENT', 'CO_PARENT', 'PERMANENT_CAREGIVER'];

      if (status === 'accepted' && allowedLevels.includes(accessLevel)) {
        return true;
      }
      // Never allow pending caregivers or caregivers without authorized access level
    }

    // 8. Temporary caregiver permission must:
    //    - Match babyId
    //    - Match caregiverId
    //    - Have status ACTIVE
    //    - Not be revoked
    //    - Have expiresAt in the future
    //    - Have the required capability enabled
    const now = new Date();
    const tempPerm = await (prisma as any).temporaryCaregiverPermission.findFirst({
      where: {
        babyId: cleanBabyId,
        caregiverId: cleanUserId,
        status: 'ACTIVE',
        revoked: false,
        expiresAt: { gt: now },
      },
      select: {
        canViewLiveMonitoring: true,
        canViewCamera: true,
        canReceiveAlerts: true,
        canPlayMusic: true,
      },
    });

    if (tempPerm) {
      if (!capability) {
        return true;
      }
      const cap = capability.trim().toLowerCase();
      switch (cap) {
        case 'telemetry':
          return tempPerm.canViewLiveMonitoring === true;
        case 'camera':
          return tempPerm.canViewCamera === true;
        case 'alerts':
          return tempPerm.canReceiveAlerts === true;
        case 'music':
          return tempPerm.canPlayMusic === true;
        default:
          return false;
      }
    }

    // Deny access if none of the explicit authorized conditions matched
    return false;
  } catch (_error) {
    // On any error, strictly deny access
    return false;
  }
}
