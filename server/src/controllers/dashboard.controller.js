import prisma from '../services/prisma.js';
import { ok, asyncHandler } from '../utils/respond.js';

export const summary = asyncHandler(async (req, res) => {
  const [totalCustomers, totalRepairs, completed, active, allRepairs, recharges] = await Promise.all([
    prisma.customer.count(),
    prisma.repairOrder.count(),
    prisma.repairOrder.count({ where: { status: 'Completed' } }),
    prisma.repairOrder.count({ where: { status: { notIn: ['Completed', 'Cancelled'] } } }),
    prisma.repairOrder.findMany({ include: { payments: true } }),
    prisma.rechargeTransaction.findMany(),
  ]);

  let totalRevenue = 0;
  let outstanding = 0;
  let pendingRepairs = 0;
  for (const r of allRepairs) {
    const paid = r.payments.reduce((s, p) => s + p.amount, 0);
    totalRevenue += paid;
    const bal = Math.max(0, r.paymentAmount - paid);
    outstanding += bal;
    if (bal > 0) pendingRepairs++;
  }
  const rechargeRevenue = recharges.reduce((s, r) => s + r.amount, 0);

  ok(res, {
    totalCustomers,
    totalRepairs,
    activeRepairs: active,
    completedRepairs: completed,
    totalRevenue,
    outstandingPayments: outstanding,
    pendingPayments: pendingRepairs,
    rechargeRevenue,
  });
});
