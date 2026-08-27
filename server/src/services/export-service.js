import prisma from '../services/prisma.js';

async function customerExport() {
  const customers = await prisma.customer.findMany({ include: { repairs: true } });
  return {
    generated_at: new Date().toISOString(),
    count: customers.length,
    data: customers.map((c) => ({
      id: c.customerId,
      name: c.name,
      phone: c.phone,
      address: c.address,
      notes: c.notes,
      total_repairs: c.repairs.length,
      created_at: c.createdAt,
    })),
  };
}

async function repairExport() {
  const repairs = await prisma.repairOrder.findMany({
    include: { payments: true, customer: true },
  });
  return {
    generated_at: new Date().toISOString(),
    count: repairs.length,
    data: repairs.map((r) => {
      const paid = r.payments.reduce((s, p) => s + p.amount, 0);
      return {
        order_number: r.orderNumber,
        customer: r.customer?.name,
        phone: r.customer?.phone,
        device_model: r.deviceModel,
        service: r.serviceUsed,
        status: r.status,
        payment_amount: r.paymentAmount,
        total_paid: paid,
        balance: Math.max(0, r.paymentAmount - paid),
        payment_status: r.paymentStatus,
        date_taken: r.dateTaken,
        date_delivered: r.dateDelivered,
        notes: r.notes,
      };
    }),
  };
}

async function paymentExport() {
  const payments = await prisma.payment.findMany({
    include: { repair: { select: { orderNumber: true } } },
  });
  return {
    generated_at: new Date().toISOString(),
    count: payments.length,
    data: payments.map((p) => ({
      order_number: p.repair?.orderNumber,
      amount: p.amount,
      method: p.method,
      note: p.note,
      paid_at: p.paidAt,
    })),
  };
}

async function rechargeExport() {
  const recharges = await prisma.rechargeTransaction.findMany();
  return {
    generated_at: new Date().toISOString(),
    count: recharges.length,
    data: recharges,
  };
}

async function fullBackup() {
  const settings = await prisma.shopSettings.findUnique({ where: { id: '1' } });
  return {
    generated_at: new Date().toISOString(),
    shop_settings: settings,
    customers: await customerExport(),
    repairs: await repairExport(),
    payments: await paymentExport(),
    recharges: await rechargeExport(),
  };
}

export const exportService = { customerExport, repairExport, paymentExport, rechargeExport, fullBackup };
