import { Router } from 'express';
import { authenticateToken } from '../../middleware/auth.middleware';
import { PrivacyController } from '../privacy/privacy.controller';

const router = Router();

router.use(authenticateToken);

// User profile management & DPDP Act compliance routes
router.get('/profile', (req, res) => {
  res.json({ message: 'User profile route active' });
});

router.get('/me/export', PrivacyController.exportData);
router.delete('/me', PrivacyController.deleteAccount);

export default router;
