import { Router } from 'express';
import * as ctrl from '../controllers/payment.controller.js';
import { validateBody } from '../middleware/validate.js';
import { paymentSchema } from '../utils/schemas.js';

const router = Router();

router.get('/', ctrl.listPayments);
router.get('/export', ctrl.exportPayments);
router.post('/', validateBody(paymentSchema), ctrl.createPayment);

export default router;
