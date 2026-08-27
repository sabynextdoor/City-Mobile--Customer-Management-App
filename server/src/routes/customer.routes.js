import { Router } from 'express';
import * as ctrl from '../controllers/customer.controller.js';
import { validateBody } from '../middleware/validate.js';
import { customerSchema } from '../utils/schemas.js';

const router = Router();

router.get('/', ctrl.listCustomers);
router.get('/export', ctrl.exportCustomers);
router.post('/', validateBody(customerSchema), ctrl.createCustomer);
router.get('/:id', ctrl.getCustomer);
router.get('/:id/repairs', ctrl.getCustomerRepairs);
router.get('/:id/payments', ctrl.getCustomerPayments);
router.get('/:id/recharges', ctrl.getCustomerRecharges);
router.put('/:id', validateBody(customerSchema.partial()), ctrl.updateCustomer);
router.delete('/:id', ctrl.deleteCustomer);

export default router;
