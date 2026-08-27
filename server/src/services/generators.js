export async function generateCustomerId(tx) {
  const count = await tx.customer.count();
  return `CM-${String(count + 1).padStart(6, '0')}`;
}

export async function generateOrderNumber(tx) {
  const year = new Date().getFullYear();
  const count = await tx.repairOrder.count();
  return `CM-${year}-${String(count + 1).padStart(5, '0')}`;
}
