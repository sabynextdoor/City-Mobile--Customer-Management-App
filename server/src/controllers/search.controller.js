import prisma from '../services/prisma.js';
import { ok, asyncHandler } from '../utils/respond.js';

export const search = asyncHandler(async (req, res) => {
  const q = String(req.query.q || '').trim().toLowerCase();
  if (!q) return ok(res, { customers: [], repairs: [], payments: [], recharges: [] });

  const [customers, repairs, recharges] = await Promise.all([
    prisma.customer.findMany({
      where: {
        OR: [
          { name: { contains: q, mode: 'insensitive' } },
          { phone: { contains: q } },
          { customerId: { contains: q, mode: 'insensitive' } },
        ],
      },
      take: 20,
    }),
    prisma.repairOrder.findMany({
      where: {
        OR: [
          { orderNumber: { contains: q, mode: 'insensitive' } },
          { deviceModel: { contains: q, mode: 'insensitive' } },
          { serviceUsed: { contains: q, mode: 'insensitive' } },
        ],
      },
      include: { payments: true, customer: true },
      take: 20,
    }),
    prisma.rechargeTransaction.findMany({
      where: { OR: [{ customerName: { contains: q, mode: 'insensitive' } }, { customerPhone: { contains: q } }] },
      take: 20,
    }),
  ]);

  const withBalance = repairs.map((r) => {
    const paid = r.payments.reduce((s, p) => s + p.amount, 0);
    return { ...r, totalPaid: paid, balance: Math.max(0, r.paymentAmount - paid) };
  });

  ok(res, { customers, repairs: withBalance, recharges });
});
