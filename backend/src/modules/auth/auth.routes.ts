import { Router } from 'express';
import { AuthController } from './auth.controller';
import { authenticateToken } from '../../middleware/auth.middleware';
import { authLimiter, refreshLimiter } from '../../middleware/rateLimiter.middleware';

const router = Router();

router.post('/register', authLimiter, AuthController.register);
router.post('/login', authLimiter, AuthController.login);
router.post('/refresh', refreshLimiter, AuthController.refresh);
router.post('/logout', AuthController.logout);
router.post('/change-password', authenticateToken, AuthController.changePassword);
router.post('/forgot-password', authLimiter, AuthController.forgotPassword);
router.post('/reset-password', authLimiter, AuthController.resetPassword);
router.get('/profile', authenticateToken, AuthController.profile);
router.patch('/profile', authenticateToken, AuthController.updateProfile);

export default router;
