import { z } from 'zod';

export const customerSchema = z.object({
  name: z.string().min(1, 'Name is required'),
  phone: z.string().min(6, 'Valid phone required'),
  alternatePhone: z.string().optional().default(''),
  address: z.string().optional().default(''),
  notes: z.string().optional().default(''),
});

export const repairSchema = z.object({
  customerId: z.string().min(1, 'customerId is required'),
  serviceUsed: z.string().min(1, 'Service is required'),
  serviceDescription: z.string().optional().default(''),
  deviceModel: z.string().optional().default(''),
  paymentAmount: z.coerce.number().min(0).default(0),
  paymentStatus: z.enum(['Pending', 'Partial', 'Paid']).default('Pending'),
  paymentMethod: z.string().optional().default('Cash'),
  status: z.string().optional().default('Received'),
  notes: z.string().optional().default(''),
});

export const statusPatchSchema = z.object({
  status: z.string().min(1, 'Status is required'),
  note: z.string().optional().default(''),
});

export const paymentSchema = z.object({
  repairId: z.string().min(1, 'repairId is required'),
  amount: z.coerce.number().positive('Amount must be positive'),
  method: z.string().optional().default('Cash'),
  note: z.string().optional().default(''),
});

export const rechargeSchema = z.object({
  customerName: z.string().optional().default(''),
  customerPhone: z.string().optional().default(''),
  provider: z.string().optional().default('Jio'),
  type: z.string().optional().default('Prepaid'),
  planName: z.string().optional().default(''),
  amount: z.coerce.number().min(0).default(0),
  validity: z.string().optional().default(''),
  transactionId: z.string().optional().default(''),
  status: z.string().optional().default('Success'),
  notes: z.string().optional().default(''),
});

export const settingsSchema = z.object({
  shopName: z.string().optional(),
  ownerName: z.string().optional(),
  phoneNumber: z.string().optional(),
  address: z.string().optional(),
  email: z.string().optional(),
  upiId: z.string().optional(),
  gstin: z.string().optional(),
  invoiceFooterMessage: z.string().optional(),
  termsAndConditions: z.string().optional(),
});
