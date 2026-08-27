import { Router } from 'express';
import * as ctrl from '../controllers/recharge.controller.js';
import { validateBody } from '../middleware/validate.js';
import { rechargeSchema } from '../utils/schemas.js';

const router = Router();

router.get('/', ctrl.listRecharges);
router.get('/export', ctrl.exportRecharges);
router.post('/', validateBody(rechargeSchema), ctrl.createRecharge);
router.put('/:id', validateBody(rechargeSchema.partial()), ctrl.updateRecharge);
router.delete('/:id', ctrl.deleteRecharge);

export default router;
