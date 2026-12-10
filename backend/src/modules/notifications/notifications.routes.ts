import { Router } from 'express';
import { authenticateToken } from '../../middleware/auth.middleware';
import { NotificationsController } from './notifications.controller';

const router = Router();

router.use(authenticateToken);

// Push token registration and revocation
router.post('/token', NotificationsController.registerToken);
router.delete('/token', NotificationsController.deleteToken);

// Real notification history
router.get('/history', NotificationsController.getHistory);

export default router;
