import bcrypt from 'bcryptjs';
import crypto from 'crypto';
import jwt from 'jsonwebtoken';
import { prisma } from '../../config/database';
import { env } from '../../config/env';
import { UserRole } from '@prisma/client';
import { TokenPayload } from './auth.types';
import { EmailService } from '../../services/emailService';
import { AuditService } from '../../services/auditService';

function hashToken(token: string): string {
  return crypto.createHash('sha256').update(token).digest('hex');
}

export class AuthService {
  // Pre-computed standard 10-round bcrypt hash used for timing-safe dummy evaluation
  private static readonly DUMMY_BCRYPT_HASH =
    '$2a$10$wK1q7eB2hHqfD9/Uq55cpeR7p7V8C2Xq8vR6wR4kX.qC0Q8uR7t6m';
  /**
   * Register a new user.
   */
  public async register(data: {
    fullName: string;
    email: string;
    passwordPlain: string;
    role?: UserRole;
  }) {
    const cleanEmail = data.email.trim().toLowerCase();

    // 1. Check duplicate email
    const existing = await prisma.user.findUnique({
      where: { email: cleanEmail },
    });
    if (existing) {
      throw { statusCode: 409, message: 'User with this email already exists.' };
    }

    // 2. Hash password (bcryptjs with 10 salt rounds)
    const passwordHash = await bcrypt.hash(data.passwordPlain, 10);

    // 3. Save user (default role is PARENT, defense-in-depth against privilege escalation)
    if (data.role && data.role !== UserRole.PARENT && data.role !== UserRole.CAREGIVER) {
      throw {
        statusCode: 403,
        message: 'Privilege escalation rejected: Public registration only permits PARENT or CAREGIVER roles.',
      };
    }
    const role = data.role === UserRole.CAREGIVER ? UserRole.CAREGIVER : UserRole.PARENT;

    const user = await prisma.user.create({
      data: {
        fullName: data.fullName,
        email: cleanEmail,
        passwordHash: passwordHash,
        role: role,
      },
      select: {
        id: true,
        fullName: true,
        email: true,
        role: true,
        createdAt: true,
      },
    });

    const accessToken = jwt.sign(
      { userId: user.id, role: user.role } as TokenPayload,
      env.JWT_SECRET,
      { expiresIn: env.JWT_EXPIRATION as any }
    );

    const refreshToken = jwt.sign(
      { userId: user.id, role: user.role, jti: crypto.randomUUID() } as any,
      env.JWT_SECRET,
      { expiresIn: env.JWT_REFRESH_EXPIRATION as any }
    );

    // Create active server-side session (hashing refresh token with family tracking)
    const familyId = crypto.randomUUID();
    const tokenHash = hashToken(refreshToken);
    const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000);
    await prisma.session.create({
      data: {
        userId: user.id,
        tokenHash,
        familyId,
        expiresAt,
      },
    });

    await AuditService.log({
      userId: user.id,
      action: 'USER_REGISTERED',
      targetTable: 'users',
      targetId: user.id,
      details: { role: user.role, email: cleanEmail },
    });

    return {
      accessToken,
      refreshToken,
      user,
    };
  }

  /**
   * Authenticate user and return tokens.
   * Constant-time bcrypt execution prevents user-enumeration timing leaks.
   */
  public async login(emailInput: string, passwordPlain: string) {
    const cleanEmail = (emailInput || '').trim().toLowerCase();

    // 1. Find user
    const user = await prisma.user.findUnique({
      where: { email: cleanEmail },
    });

    // Timing-Safe Execution: Always perform bcrypt comparison even if user does not exist
    const hashToCompare = user ? user.passwordHash : AuthService.DUMMY_BCRYPT_HASH;
    const isValid = await bcrypt.compare(passwordPlain || '', hashToCompare);

    if (!user || !isValid) {
      await AuditService.log({
        userId: user ? user.id : null,
        action: 'FAILED_LOGIN',
        targetTable: 'users',
        targetId: user ? user.id : undefined,
        details: { attemptedEmail: cleanEmail },
      });
      throw { statusCode: 401, message: 'Invalid email or password.' };
    }

    // 2. Generate Access Token (15 minutes)
    const accessToken = jwt.sign(
      { userId: user.id, role: user.role } as TokenPayload,
      env.JWT_SECRET,
      { expiresIn: env.JWT_EXPIRATION as any }
    );

    // 3. Generate Refresh Token (7 days)
    const refreshToken = jwt.sign(
      { userId: user.id, role: user.role, jti: crypto.randomUUID() } as any,
      env.JWT_SECRET,
      { expiresIn: env.JWT_REFRESH_EXPIRATION as any }
    );

    // 4. Create active server-side session with distinct familyId
    const familyId = crypto.randomUUID();
    const tokenHash = hashToken(refreshToken);
    const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000);
    await prisma.session.create({
      data: {
        userId: user.id,
        tokenHash,
        familyId,
        expiresAt,
      },
    });

    await AuditService.log({
      userId: user.id,
      action: 'USER_REGISTERED',
      targetTable: 'users',
      targetId: user.id,
      details: { role: user.role, email: cleanEmail },
    });

    return {
      accessToken,
      refreshToken,
      user: {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        role: user.role,
      },
    };
  }

  /**
   * Generate new access token from refresh token with token rotation and session verification.
   */
  public async refresh(refreshToken: string) {
    if (!refreshToken) {
      throw { statusCode: 401, message: 'Refresh token required.' };
    }

    let decoded: TokenPayload;
    try {
      decoded = jwt.verify(refreshToken, env.JWT_SECRET, { algorithms: ['HS256'] }) as TokenPayload;
    } catch {
      throw { statusCode: 401, message: 'Invalid or expired refresh token.' };
    }

    // 1. Hash incoming refresh token and check active server-side session
    const tokenHash = hashToken(refreshToken);
    const session = await prisma.session.findUnique({
      where: { tokenHash },
    });

    if (!session || session.expiresAt <= new Date() || session.userId !== decoded.userId) {
      throw { statusCode: 401, message: 'Invalid or expired refresh token.' };
    }

    const now = Date.now();
    const GRACE_WINDOW_MS = 10000; // ~10-second grace window for legitimate concurrent network races

    // 2. REFRESH TOKEN REUSE DETECTION
    if (session.revokedAt !== null) {
      const timeSinceRevocation = now - session.revokedAt.getTime();

      if (timeSinceRevocation > GRACE_WINDOW_MS) {
        // Token compromised! Revoke the entire session family
        if (session.familyId) {
          await prisma.session.updateMany({
            where: {
              familyId: session.familyId,
              revokedAt: null,
            },
            data: { revokedAt: new Date() },
          });
        } else {
          await prisma.session.updateMany({
            where: {
              userId: session.userId,
              revokedAt: null,
            },
            data: { revokedAt: new Date() },
          });
        }

        console.warn(`[SECURITY ALERT] Refresh token reuse detected outside grace window. Revoked session family for user ${session.userId}.`);
        throw {
          statusCode: 401,
          message: 'Refresh token reuse detected. All sessions in this family have been revoked for security.',
          code: 'TOKEN_REUSE_DETECTED',
        };
      }

      // Within grace window (<= 10 seconds): legitimate network race
      // Reject this replayed request without destroying the rest of the session family
      throw {
        statusCode: 401,
        message: 'Invalid or expired refresh token.',
      };
    }

    // 3. Normal rotation flow: Look up user
    const user = await prisma.user.findUnique({
      where: { id: decoded.userId },
    });
    if (!user) {
      throw { statusCode: 401, message: 'User not found.' };
    }

    // 4. Atomically revoke current session
    await prisma.session.update({
      where: { id: session.id },
      data: { revokedAt: new Date() },
    });

    const newAccessToken = jwt.sign(
      { userId: user.id, role: user.role } as TokenPayload,
      env.JWT_SECRET,
      { expiresIn: env.JWT_EXPIRATION as any }
    );

    const newRefreshToken = jwt.sign(
      { userId: user.id, role: user.role, jti: crypto.randomUUID() } as any,
      env.JWT_SECRET,
      { expiresIn: env.JWT_REFRESH_EXPIRATION as any }
    );

    const newTokenHash = hashToken(newRefreshToken);
    const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000);

    // Propagate familyId to the successor session
    await prisma.session.create({
      data: {
        userId: user.id,
        tokenHash: newTokenHash,
        familyId: session.familyId || crypto.randomUUID(),
        expiresAt,
      },
    });

    return {
      accessToken: newAccessToken,
      refreshToken: newRefreshToken,
    };
  }

  /**
   * Invalidate a specific device session (Logout).
   */
  public async logout(refreshToken: string) {
    if (refreshToken && refreshToken.trim() !== '') {
      const tokenHash = hashToken(refreshToken);
      await prisma.session.updateMany({
        where: { tokenHash, revokedAt: null },
        data: { revokedAt: new Date() },
      });
    }
    return { message: 'Logged out successfully.' };
  }

  /**
   * Revoke all active sessions for a user (e.g. security breach, password change).
   */
  public async revokeAllUserSessions(userId: string) {
    await prisma.session.updateMany({
      where: { userId, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    return { message: 'All user sessions revoked successfully.' };
  }

  /**
   * Fetch User Profile by ID.
   */
  public async getProfile(userId: string) {
    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        fullName: true,
        email: true,
        role: true,
        createdAt: true,
      },
    });

    if (!user) {
      throw { statusCode: 404, message: 'User profile not found.' };
    }

    return user;
  }

  /**
   * Update User Profile by ID.
   * Enforces email trimming and lowercasing to match registration normalization.
   */
  public async updateProfile(userId: string, data: { fullName?: string; email?: string }) {
    let cleanEmail: string | undefined = undefined;

    // If email is changing, normalize and check duplicate email
    if (data.email) {
      cleanEmail = data.email.trim().toLowerCase();
      const existing = await prisma.user.findUnique({
        where: { email: cleanEmail },
      });
      if (existing && existing.id !== userId) {
        throw { statusCode: 409, message: 'User with this email already exists.' };
      }
    }

    const updated = await prisma.user.update({
      where: { id: userId },
      data: {
        fullName: data.fullName?.trim() || undefined,
        email: cleanEmail || undefined,
      },
      select: {
        id: true,
        fullName: true,
        email: true,
        role: true,
        createdAt: true,
        updatedAt: true,
      },
    });

    return updated;
  }

  /**
   * Change user password.
   * Requires current password verification and revokes other active sessions.
   */
  public async changePassword(
    userId: string,
    currentPasswordPlain: string,
    newPasswordPlain: string,
    currentRefreshToken?: string
  ) {
    if (!currentPasswordPlain || !newPasswordPlain) {
      throw { statusCode: 400, message: 'Current password and new password are required.' };
    }

    if (newPasswordPlain.length < 8) {
      throw { statusCode: 400, message: 'New password must be at least 8 characters long.' };
    }

    const user = await prisma.user.findUnique({ where: { id: userId } });
    if (!user) {
      throw { statusCode: 404, message: 'User not found.' };
    }

    const isMatch = await bcrypt.compare(currentPasswordPlain, user.passwordHash);
    if (!isMatch) {
      throw { statusCode: 400, message: 'Current password does not match.' };
    }

    const newHash = await bcrypt.hash(newPasswordPlain, 10);
    await prisma.user.update({
      where: { id: userId },
      data: { passwordHash: newHash },
    });

    // Revoke other sessions: keep current session active if provided, else revoke all
    if (currentRefreshToken && currentRefreshToken.trim() !== '') {
      const currentHash = hashToken(currentRefreshToken);
      await prisma.session.updateMany({
        where: {
          userId,
          revokedAt: null,
          tokenHash: { not: currentHash },
        },
        data: { revokedAt: new Date() },
      });
    } else {
      await prisma.session.updateMany({
        where: { userId, revokedAt: null },
        data: { revokedAt: new Date() },
      });
    }

    return {
      success: true,
      message: 'Password changed successfully. Other active sessions have been revoked.',
    };
  }

  /**
   * Request password reset instructions.
   * Generates single-use 15-minute token, stores SHA-256 hash in DB, and sends via EmailProvider interface.
   * Strictly prevents user enumeration: always returns the identical generic success response.
   */
  public async forgotPassword(emailInput: string) {
    const cleanEmail = (emailInput || '').trim().toLowerCase();

    const user = await prisma.user.findUnique({
      where: { email: cleanEmail },
    });

    if (user) {
      const rawToken = crypto.randomBytes(32).toString('hex');
      const tokenHash = hashToken(rawToken);
      const expiresAt = new Date(Date.now() + 15 * 60 * 1000); // 15 minutes

      // Invalidate any previously unused reset tokens for this user
      await prisma.passwordResetToken.updateMany({
        where: { userId: user.id, usedAt: null },
        data: { usedAt: new Date() },
      });

      await prisma.passwordResetToken.create({
        data: {
          userId: user.id,
          tokenHash,
          expiresAt,
        },
      });

      // Dispatch via EmailService provider interface
      await EmailService.getInstance().sendPasswordResetEmail(user.email, rawToken);
    }

    // Always return neutral response to prevent email enumeration
    return {
      success: true,
      message: 'If an account with that email exists, password reset instructions have been sent.',
    };
  }

  /**
   * Reset password using single-use 15-minute token.
   * Invalidates token upon use and revokes all active sessions for the user.
   */
  public async resetPassword(token: string, newPasswordPlain: string) {
    if (!token || !newPasswordPlain) {
      throw { statusCode: 400, message: 'Token and new password are required.' };
    }

    if (newPasswordPlain.length < 8) {
      throw { statusCode: 400, message: 'Password must be at least 8 characters long.' };
    }

    const tokenHash = hashToken(token);
    const resetRecord = await prisma.passwordResetToken.findUnique({
      where: { tokenHash },
    });

    const now = new Date();
    if (!resetRecord || resetRecord.usedAt !== null || resetRecord.expiresAt < now) {
      throw { statusCode: 400, message: 'Invalid or expired password reset token.' };
    }

    // Single-use: Mark token as consumed
    await prisma.passwordResetToken.update({
      where: { id: resetRecord.id },
      data: { usedAt: now },
    });

    // Hash new password and update user
    const newHash = await bcrypt.hash(newPasswordPlain, 10);
    await prisma.user.update({
      where: { id: resetRecord.userId },
      data: { passwordHash: newHash },
    });

    // Revoke all existing sessions for this user
    await prisma.session.updateMany({
      where: { userId: resetRecord.userId, revokedAt: null },
      data: { revokedAt: now },
    });

    return {
      success: true,
      message: 'Password reset successfully. All previous sessions revoked. Please log in with your new password.',
    };
  }
}
