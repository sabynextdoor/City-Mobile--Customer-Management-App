import { Router } from 'express';
import * as ctrl from '../controllers/repair.controller.js';
import { validateBody } from '../middleware/validate.js';
import { repairSchema, statusPatchSchema } from '../utils/schemas.js';

const router = Router();

router.get('/', ctrl.listRepairs);
router.get('/export', ctrl.exportRepairs);
router.post('/', validateBody(repairSchema), ctrl.createRepair);
router.get('/:id', ctrl.getRepair);
router.get('/:id/history', ctrl.getRepairHistory);
router.get('/:id/payments', ctrl.getRepairPayments);
router.patch('/:id/status', validateBody(statusPatchSchema), ctrl.updateRepairStatus);
router.delete('/:id', ctrl.deleteRepair);

export default router;
