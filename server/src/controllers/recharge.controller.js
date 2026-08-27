import prisma from '../services/prisma.js';
import { ok, asyncHandler } from '../utils/respond.js';
import { exportService } from '../services/export-service.js';

export const listRecharges = asyncHandler(async (req, res) => {
  const recharges = await prisma.rechargeTransaction.findMany({ orderBy: { dateTaken: 'desc' } });
  ok(res, recharges);
});

export const createRecharge = asyncHandler(async (req, res) => {
  const recharge = await prisma.rechargeTransaction.create({ data: req.body });
  ok(res, recharge, 'Recharge recorded', 201);
});

export const updateRecharge = asyncHandler(async (req, res) => {
  const recharge = await prisma.rechargeTransaction.update({
    where: { id: req.params.id },
    data: req.body,
  });
  ok(res, recharge, 'Recharge updated');
});

export const deleteRecharge = asyncHandler(async (req, res) => {
  await prisma.rechargeTransaction.delete({ where: { id: req.params.id } });
  ok(res, null, 'Recharge deleted');
});

export const exportRecharges = asyncHandler(async (req, res) => {
  ok(res, await exportService.exportRecharges());
});
