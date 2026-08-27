import prisma from '../services/prisma.js';
import { ok, asyncHandler } from '../utils/respond.js';

export const getSettings = asyncHandler(async (req, res) => {
  const settings = await prisma.shopSettings.findUnique({ where: { id: '1' } });
  ok(res, settings);
});

export const updateSettings = asyncHandler(async (req, res) => {
  const settings = await prisma.shopSettings.upsert({
    where: { id: '1' },
    update: req.body,
    create: { id: '1', ...req.body },
  });
  ok(res, settings, 'Settings updated');
});
