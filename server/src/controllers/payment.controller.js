import prisma from '../services/prisma.js';
import { ok, fail, asyncHandler } from '../utils/respond.js';
import { exportService } from '../services/export-service.js';

export const listPayments = asyncHandler(async (req, res) => {
  const payments = await prisma.payment.findMany({
    orderBy: { paidAt: 'desc' },
    include: { repair: { select: { orderNumber: true, customerId: true } } },
  });
  ok(res, payments);
});

export const createPayment = asyncHandler(async (req, res) => {
  const repair = await prisma.repairOrder.findUnique({
    where: { id: req.body.repairId },
    include: { payments: true },
  });
  if (!repair) return fail(res, 'Repair not found', [], 404);

  const payment = await prisma.$transaction(async (tx) => {
    const p = await tx.payment.create({
      data: {
        repairId: repair.id,
        amount: req.body.amount,
        method: req.body.method,
        note: req.body.note,
      },
    });
    const paid = repair.payments.reduce((s, x) => s + x.amount, 0) + p.amount;
    const status = paid >= repair.paymentAmount ? 'Paid' : 'Partial';
    await tx.repairOrder.update({ where: { id: repair.id }, data: { paymentStatus: status } });
    return p;
  });
  ok(res, payment, 'Payment recorded', 201);
});

export const exportPayments = asyncHandler(async (req, res) => {
  ok(res, await exportService.exportPayments());
});
