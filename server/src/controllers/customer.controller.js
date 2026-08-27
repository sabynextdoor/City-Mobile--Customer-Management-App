import prisma from '../services/prisma.js';
import { ok, fail, asyncHandler } from '../utils/respond.js';
import { generateCustomerId } from '../services/generators.js';
import { exportService } from '../services/export-service.js';

export const listCustomers = asyncHandler(async (req, res) => {
  const customers = await prisma.customer.findMany({
    orderBy: { createdAt: 'desc' },
    include: { repairs: true },
  });
  const data = customers.map((c) => ({
    ...c,
    stats: {
      totalRepairs: c.repairs.length,
      outstanding: c.repairs.reduce((s, r) => s + (r.paymentStatus === 'Paid' ? 0 : r.paymentAmount), 0),
    },
  }));
  ok(res, data);
});

export const getCustomer = asyncHandler(async (req, res) => {
  const c = await prisma.customer.findUnique({
    where: { id: req.params.id },
    include: { repairs: { orderBy: { createdAt: 'desc' }, include: { payments: true } } },
  });
  if (!c) return fail(res, 'Customer not found', [], 404);
  ok(res, c);
});

export const getCustomerRepairs = asyncHandler(async (req, res) => {
  const repairs = await prisma.repairOrder.findMany({
    where: { customerId: req.params.id },
    orderBy: { createdAt: 'desc' },
    include: { payments: true, history: true },
  });
  ok(res, repairs);
});

export const getCustomerPayments = asyncHandler(async (req, res) => {
  const payments = await prisma.payment.findMany({
    where: { repair: { customerId: req.params.id } },
    orderBy: { paidAt: 'desc' },
    include: { repair: { select: { orderNumber: true } } },
  });
  ok(res, payments);
});

export const getCustomerRecharges = asyncHandler(async (req, res) => {
  const customer = await prisma.customer.findUnique({ where: { id: req.params.id } });
  if (!customer) return fail(res, 'Customer not found', [], 404);
  const recharges = await prisma.rechargeTransaction.findMany({
    where: { customerPhone: customer.phone },
    orderBy: { dateTaken: 'desc' },
  });
  ok(res, recharges);
});

export const createCustomer = asyncHandler(async (req, res) => {
  const customer = await prisma.$transaction(async (tx) => {
    const customerId = await generateCustomerId(tx);
    return tx.customer.create({ data: { ...req.body, customerId } });
  });
  ok(res, customer, 'Customer created', 201);
});

export const updateCustomer = asyncHandler(async (req, res) => {
  const exists = await prisma.customer.findUnique({ where: { id: req.params.id } });
  if (!exists) return fail(res, 'Customer not found', [], 404);
  const customer = await prisma.customer.update({
    where: { id: req.params.id },
    data: req.body,
  });
  ok(res, customer, 'Customer updated');
});

export const deleteCustomer = asyncHandler(async (req, res) => {
  const exists = await prisma.customer.findUnique({ where: { id: req.params.id } });
  if (!exists) return fail(res, 'Customer not found', [], 404);
  await prisma.customer.delete({ where: { id: req.params.id } });
  ok(res, null, 'Customer deleted');
});

export const exportCustomers = asyncHandler(async (req, res) => {
  const data = await exportService.exportCustomers();
  ok(res, data);
});
