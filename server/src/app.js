import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import customerRoutes from './routes/customer.routes.js';
import repairRoutes from './routes/repair.routes.js';
import paymentRoutes from './routes/payment.routes.js';
import rechargeRoutes from './routes/recharge.routes.js';
import settingsRoutes from './routes/settings.routes.js';
import miscRoutes from './routes/misc.routes.js';
import { ok, fail } from './utils/respond.js';

const app = express();

app.use(helmet());
app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(morgan('dev'));

app.get('/api/health', (_req, res) => {
  ok(res, { status: 'ok', timestamp: new Date().toISOString() });
});

app.use('/api/settings', settingsRoutes);
app.use('/api/customers', customerRoutes);
app.use('/api/repairs', repairRoutes);
app.use('/api/payments', paymentRoutes);
app.use('/api/recharges', rechargeRoutes);
app.use('/api', miscRoutes);

app.use((_req, res) => fail(res, 'Not Found', [], 404));

app.use((err, _req, res, _next) => {
  console.error(err);
  const status = err.status || 500;
  fail(res, err.message || 'Internal Server Error', [], status);
});

export default app;
