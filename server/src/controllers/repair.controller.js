import prisma from '../services/prisma.js';
import { ok, fail, asyncHandler } from '../utils/respond.js';
import { generateOrderNumber } from '../services/generators.js';
import { exportService } from '../services/export-service.js';

function withBalance(r) {
  const paid = r.payments.reduce((s, p) => s + p.amount, 0);
  return { ...r, totalPaid: paid, balance: Math.max(0, r.paymentAmount - paid) };
}

export const listRepairs = asyncHandler(async (req, res) => {
  const { status } = req.query;
  const where = status ? { status } : {};
  const repairs = await prisma.repairOrder.findMany({
    where,
    orderBy: { createdAt: 'desc' },
    include: { payments: true, customer: { select: { customerId: true, name: true, phone: true } } },
  });
  ok(res, repairs.map(withBalance));
});

export const getRepair = asyncHandler(async (req, res) => {
  const r = await prisma.repairOrder.findUnique({
    where: { id: req.params.id },
    include: { payments: { orderBy: { paidAt: 'desc' } }, history: { orderBy: { changedAt: 'asc' } }, customer: true },
  });
  if (!r) return fail(res, 'Repair not found', [], 404);
  ok(res, withBalance(r));
});

export const getRepairHistory = asyncHandler(async (req, res) => {
  const history = await prisma.statusHistory.findMany({
    where: { repairId: req.params.id },
    orderBy: { changedAt: 'asc' },
  });
  ok(res, history);
});

export const getRepairPayments = asyncHandler(async (req, res) => {
  const payments = await prisma.payment.findMany({
    where: { repairId: req.params.id },
    orderBy: { paidAt: 'desc' },
  });
  ok(res, payments);
});

export const createRepair = asyncHandler(async (req, res) => {
  const customer = await prisma.customer.findUnique({ where: { id: req.body.customerId } });
  if (!customer) return fail(res, 'Customer not found', [], 404);

  const repair = await prisma.$transaction(async (tx) => {
    const orderNumber = await generateOrderNumber(tx);
    return tx.repairOrder.create({
      data: {
        orderNumber,
        customerId: customer.id,
        serviceUsed: req.body.serviceUsed,
        serviceDescription: req.body.serviceDescription,
        deviceModel: req.body.deviceModel,
        paymentAmount: req.body.paymentAmount,
        paymentStatus: req.body.paymentStatus,
        paymentMethod: req.body.paymentMethod,
        status: req.body.status,
        notes: req.body.notes,
        history: { create: { toStatus: req.body.status, note: 'Repair created' } },
      },
      include: { customer: true },
    });
  });
  ok(res, repair, 'Repair created', 201);
});

export const updateRepairStatus = asyncHandler(async (req, res) => {
  const repair = await prisma.repairOrder.findUnique({ where: { id: req.params.id } });
  if (!repair) return fail(res, 'Repair not found', [], 404);

  const updated = await prisma.$transaction(async (tx) => {
    const result = await tx.repairOrder.update({
      where: { id: req.params.id },
      data: {
        status: req.body.status,
        dateDelivered: req.body.status === 'Delivered' ? new Date() : repair.dateDelivered,
        history: {
          create: { fromStatus: repair.status, toStatus: req.body.status, note: req.body.note || '' },
        },
      },
      include: { payments: true },
    });
    return result;
  });
  ok(res, withBalance(updated), 'Status updated');
});

export const deleteRepair = asyncHandler(async (req, res) => {
  const exists = await prisma.repairOrder.findUnique({ where: { id: req.params.id } });
  if (!exists) return fail(res, 'Repair not found', [], 404);
  await prisma.repairOrder.delete({ where: { id: req.params.id } });
  ok(res, null, 'Repair deleted');
});

export const exportRepairs = asyncHandler(async (req, res) => {
  ok(res, await exportService.exportRepairs());
});
