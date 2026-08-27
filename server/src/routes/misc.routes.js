import { Router } from 'express';
import * as searchCtrl from '../controllers/search.controller.js';
import * as dashCtrl from '../controllers/dashboard.controller.js';
import { exportService } from '../services/export-service.js';
import { ok, asyncHandler } from '../utils/respond.js';

const router = Router();

router.get('/search', searchCtrl.search);
router.get('/dashboard/summary', dashCtrl.summary);

router.get('/export/full-backup.json', asyncHandler(async (_req, res) => {
  ok(res, await exportService.fullBackup());
}));
router.get('/export/customers.json', asyncHandler(async (_req, res) => {
  ok(res, await exportService.customerExport());
}));
router.get('/export/repairs.json', asyncHandler(async (_req, res) => {
  ok(res, await exportService.repairExport());
}));
router.get('/export/payments.json', asyncHandler(async (_req, res) => {
  ok(res, await exportService.paymentExport());
}));
router.get('/export/recharges.json', asyncHandler(async (_req, res) => {
  ok(res, await exportService.rechargeExport());
}));

export default router;
