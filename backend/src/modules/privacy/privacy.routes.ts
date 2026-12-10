import { Router } from 'express';
import { PrivacyController } from './privacy.controller';
import { authenticateToken } from '../../middleware/auth.middleware';

const router = Router();

// Public Privacy Policy & Child Data Notice endpoint
router.get('/policy', PrivacyController.getPolicy);

// Protected DPDP User Rights endpoints
router.post('/consent', authenticateToken, PrivacyController.recordConsent);
router.get('/export', authenticateToken, PrivacyController.exportData);
router.delete('/account', authenticateToken, PrivacyController.deleteAccount);

export default router;
