import 'dotenv/config';
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { createClient } from '@supabase/supabase-js';

const app = express();
const PORT = process.env.PORT || 3000;
const DEV_MODE = process.env.NODE_ENV !== 'production';

const supabase = createClient(
  process.env.SUPABASE_URL || '',
  process.env.SUPABASE_ANON_KEY || ''
);

app.use(helmet());
app.use(cors());
app.use(express.json({ limit: '1mb' }));

const apiLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 200,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: 'Too many requests, please try again later.' }
});

const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 20,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: 'Too many auth attempts, please try again later.' }
});

app.use('/api/', apiLimiter);
app.use('/api/auth/login', authLimiter);
app.use('/api/auth/register', authLimiter);

// ─── Helpers ──────────────────────────────────────────────────────────────────

function sanitize(str) {
  if (typeof str !== 'string') return str;
  return str.replace(/[<>]/g, '').trim();
}

function sanitizeObject(obj) {
  if (!obj || typeof obj !== 'object') return obj;
  const cleaned = {};
  for (const [key, value] of Object.entries(obj)) {
    if (typeof value === 'string') {
      cleaned[key] = sanitize(value);
    } else {
      cleaned[key] = value;
    }
  }
  return cleaned;
}

function generateToken(user) {
  return jwt.sign(
    { id: user.id, email: user.email, role: user.role, full_name: user.full_name },
    process.env.JWT_SECRET,
    { expiresIn: '24h' }
  );
}

function paginate(query) {
  const page = Math.max(1, parseInt(query.page) || 1);
  const limit = Math.min(100, Math.max(1, parseInt(query.limit) || 20));
  const offset = (page - 1) * limit;
  return { page, limit, offset };
}

// ─── Auth Middleware ───────────────────────────────────────────────────────────

async function authMiddleware(req, res, next) {
  if (DEV_MODE && req.headers['x-dev-skip'] === 'true') {
    req.user = { id: 'dev-user', email: 'dev@citymobile.local', role: 'admin', full_name: 'Developer' };
    return next();
  }

  const header = req.headers.authorization;
  if (!header || !header.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Authentication required.' });
  }

  try {
    const token = header.split(' ')[1];
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded;
    next();
  } catch (err) {
    return res.status(401).json({ error: 'Invalid or expired token.' });
  }
}

function requireAdmin(req, res, next) {
  if (req.user.role !== 'admin') {
    return res.status(403).json({ error: 'Admin access required.' });
  }
  next();
}

// ─── Validation Helpers ───────────────────────────────────────────────────────

function validateEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

function validateRequired(fields, body) {
  const missing = fields.filter(f => !body[f] || (typeof body[f] === 'string' && !body[f].trim()));
  if (missing.length > 0) {
    return `Missing required fields: ${missing.join(', ')}`;
  }
  return null;
}

// ═══════════════════════════════════════════════════════════════════════════════
// AUTH ROUTES
// ═══════════════════════════════════════════════════════════════════════════════

app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) {
      return res.status(400).json({ error: 'Email and password are required.' });
    }

    const { data: users, error } = await supabase
      .from('staff')
      .select('*')
      .eq('email', sanitize(email))
      .eq('is_active', true)
      .limit(1);

    if (error) throw error;
    if (!users || users.length === 0) {
      return res.status(401).json({ error: 'Invalid email or password.' });
    }

    const user = users[0];
    const validPassword = await bcrypt.compare(password, user.password_hash);
    if (!validPassword) {
      return res.status(401).json({ error: 'Invalid email or password.' });
    }

    const token = generateToken(user);
    const { password_hash, ...safeUser } = user;

    res.json({ token, user: safeUser });
  } catch (err) {
    console.error('Login error:', err.message);
    res.status(500).json({ error: 'Login failed.' });
  }
});

app.post('/api/auth/register', authMiddleware, requireAdmin, async (req, res) => {
  try {
    const { email, password, full_name, role } = req.body;
    const validationError = validateRequired(['email', 'password', 'full_name'], req.body);
    if (validationError) return res.status(400).json({ error: validationError });

    if (!validateEmail(email)) {
      return res.status(400).json({ error: 'Invalid email format.' });
    }

    if (password.length < 6) {
      return res.status(400).json({ error: 'Password must be at least 6 characters.' });
    }

    const allowedRoles = ['admin', 'technician', 'cashier'];
    const userRole = allowedRoles.includes(role) ? role : 'technician';

    const { data: existing } = await supabase
      .from('staff')
      .select('id')
      .eq('email', sanitize(email))
      .limit(1);

    if (existing && existing.length > 0) {
      return res.status(409).json({ error: 'A user with this email already exists.' });
    }

    const password_hash = await bcrypt.hash(password, 12);

    const { data, error } = await supabase
      .from('staff')
      .insert([{
        email: sanitize(email),
        password_hash,
        full_name: sanitize(full_name),
        role: userRole,
        is_active: true
      }])
      .select()
      .single();

    if (error) throw error;

    const { password_hash: _, ...safeUser } = data;
    res.status(201).json({ user: safeUser });
  } catch (err) {
    console.error('Register error:', err.message);
    res.status(500).json({ error: 'Registration failed.' });
  }
});

app.get('/api/auth/me', authMiddleware, async (req, res) => {
  try {
    const { data: user, error } = await supabase
      .from('staff')
      .select('id, email, full_name, role, is_active, created_at')
      .eq('id', req.user.id)
      .single();

    if (error || !user) {
      return res.status(404).json({ error: 'User not found.' });
    }

    res.json({ user });
  } catch (err) {
    console.error('Me error:', err.message);
    res.status(500).json({ error: 'Failed to fetch user.' });
  }
});

// ═══════════════════════════════════════════════════════════════════════════════
// SERVICE ENTRIES ROUTES
// ═══════════════════════════════════════════════════════════════════════════════

app.get('/api/services', authMiddleware, async (req, res) => {
  try {
    const { page, limit, offset } = paginate(req.query);
    const { search, status, service_type, sort_by, sort_order } = req.query;

    let query = supabase
      .from('service_entries')
      .select('*', { count: 'exact' });

    if (search) {
      const term = sanitize(search);
      query = query.or(
        `customer_name.ilike.%${term}%,phone_number.ilike.%${term}%,device_model.ilike.%${term}%,device_imei.ilike.%${term}%`
      );
    }

    if (status) {
      query = query.eq('status', sanitize(status));
    }

    if (service_type) {
      query = query.eq('service_type', sanitize(service_type));
    }

    const allowedSorts = ['created_at', 'customer_name', 'status', 'price', 'estimated_completion'];
    const sortField = allowedSorts.includes(sort_by) ? sort_by : 'created_at';
    const sortDirection = sort_order === 'asc' ? true : false;
    query = query.order(sortField, { ascending: sortDirection });

    query = query.range(offset, offset + limit - 1);

    const { data, error, count } = await query;
    if (error) throw error;

    const totalPages = Math.ceil((count || 0) / limit);

    res.json({
      data: data || [],
      pagination: {
        page,
        limit,
        total: count || 0,
        totalPages
      }
    });
  } catch (err) {
    console.error('List services error:', err.message);
    res.status(500).json({ error: 'Failed to fetch services.' });
  }
});

app.get('/api/services/:id', authMiddleware, async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('service_entries')
      .select('*')
      .eq('id', req.params.id)
      .single();

    if (error || !data) {
      return res.status(404).json({ error: 'Service entry not found.' });
    }

    res.json({ data });
  } catch (err) {
    console.error('Get service error:', err.message);
    res.status(500).json({ error: 'Failed to fetch service entry.' });
  }
});

app.post('/api/services', authMiddleware, async (req, res) => {
  try {
    const required = ['customer_name', 'phone_number', 'device_model', 'problem_description', 'service_type'];
    const validationError = validateRequired(required, req.body);
    if (validationError) return res.status(400).json({ error: validationError });

    const cleaned = sanitizeObject({
      customer_name: req.body.customer_name,
      phone_number: req.body.phone_number,
      device_model: req.body.device_model,
      device_imei: req.body.device_imei || '',
      problem_description: req.body.problem_description,
      service_type: req.body.service_type,
      status: 'pending',
      price: parseFloat(req.body.price) || 0,
      deposit: parseFloat(req.body.deposit) || 0,
      estimated_completion: req.body.estimated_completion || null,
      notes: req.body.notes || '',
      assigned_to: req.body.assigned_to || null,
      created_by: req.user.id
    });

    const { data, error } = await supabase
      .from('service_entries')
      .insert([cleaned])
      .select()
      .single();

    if (error) throw error;

    res.status(201).json({ data });
  } catch (err) {
    console.error('Create service error:', err.message);
    res.status(500).json({ error: 'Failed to create service entry.' });
  }
});

app.put('/api/services/:id', authMiddleware, async (req, res) => {
  try {
    const { data: existing } = await supabase
      .from('service_entries')
      .select('id')
      .eq('id', req.params.id)
      .single();

    if (!existing) {
      return res.status(404).json({ error: 'Service entry not found.' });
    }

    const allowedFields = [
      'customer_name', 'phone_number', 'device_model', 'device_imei',
      'problem_description', 'service_type', 'status', 'price', 'deposit',
      'estimated_completion', 'notes', 'assigned_to'
    ];

    const updates = {};
    for (const field of allowedFields) {
      if (req.body[field] !== undefined) {
        if (typeof req.body[field] === 'string') {
          updates[field] = sanitize(req.body[field]);
        } else {
          updates[field] = req.body[field];
        }
      }
    }

    if (Object.keys(updates).length === 0) {
      return res.status(400).json({ error: 'No fields to update.' });
    }

    updates.updated_at = new Date().toISOString();

    const { data, error } = await supabase
      .from('service_entries')
      .update(updates)
      .eq('id', req.params.id)
      .select()
      .single();

    if (error) throw error;

    res.json({ data });
  } catch (err) {
    console.error('Update service error:', err.message);
    res.status(500).json({ error: 'Failed to update service entry.' });
  }
});

app.delete('/api/services/:id', authMiddleware, requireAdmin, async (req, res) => {
  try {
    const { data: existing } = await supabase
      .from('service_entries')
      .select('id')
      .eq('id', req.params.id)
      .single();

    if (!existing) {
      return res.status(404).json({ error: 'Service entry not found.' });
    }

    const { error } = await supabase
      .from('service_entries')
      .delete()
      .eq('id', req.params.id);

    if (error) throw error;

    res.json({ message: 'Service entry deleted.' });
  } catch (err) {
    console.error('Delete service error:', err.message);
    res.status(500).json({ error: 'Failed to delete service entry.' });
  }
});

app.put('/api/services/:id/complete', authMiddleware, async (req, res) => {
  try {
    const { data, error: fetchErr } = await supabase
      .from('service_entries')
      .select('id, status')
      .eq('id', req.params.id)
      .single();

    if (fetchErr || !data) {
      return res.status(404).json({ error: 'Service entry not found.' });
    }

    const { data: updated, error } = await supabase
      .from('service_entries')
      .update({
        status: 'completed',
        updated_at: new Date().toISOString()
      })
      .eq('id', req.params.id)
      .select()
      .single();

    if (error) throw error;

    res.json({ data: updated });
  } catch (err) {
    console.error('Complete service error:', err.message);
    res.status(500).json({ error: 'Failed to complete service.' });
  }
});

app.put('/api/services/:id/ready', authMiddleware, async (req, res) => {
  try {
    const { data, error: fetchErr } = await supabase
      .from('service_entries')
      .select('id')
      .eq('id', req.params.id)
      .single();

    if (fetchErr || !data) {
      return res.status(404).json({ error: 'Service entry not found.' });
    }

    const { data: updated, error } = await supabase
      .from('service_entries')
      .update({
        status: 'ready',
        updated_at: new Date().toISOString()
      })
      .eq('id', req.params.id)
      .select()
      .single();

    if (error) throw error;

    res.json({ data: updated });
  } catch (err) {
    console.error('Ready service error:', err.message);
    res.status(500).json({ error: 'Failed to mark service as ready.' });
  }
});

// ═══════════════════════════════════════════════════════════════════════════════
// CUSTOMERS ROUTES
// ═══════════════════════════════════════════════════════════════════════════════

app.get('/api/customers', authMiddleware, async (req, res) => {
  try {
    const { page, limit, offset } = paginate(req.query);
    const { search } = req.query;

    let query = supabase
      .from('service_entries')
      .select('customer_name, phone_number', { count: 'exact' });

    if (search) {
      const term = sanitize(search);
      query = query.or(`customer_name.ilike.%${term}%,phone_number.ilike.%${term}%`);
    }

    query = query.order('customer_name', { ascending: true });

    const { data, error, count } = await query;
    if (error) throw error;

    const customerMap = new Map();
    for (const row of data || []) {
      const key = `${row.customer_name}__${row.phone_number}`;
      if (!customerMap.has(key)) {
        customerMap.set(key, {
          customer_name: row.customer_name,
          phone_number: row.phone_number
        });
      }
    }

    const allCustomers = Array.from(customerMap.values());
    const total = allCustomers.length;
    const paginatedCustomers = allCustomers.slice(offset, offset + limit);

    res.json({
      data: paginatedCustomers,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit)
      }
    });
  } catch (err) {
    console.error('List customers error:', err.message);
    res.status(500).json({ error: 'Failed to fetch customers.' });
  }
});

app.get('/api/customers/:name', authMiddleware, async (req, res) => {
  try {
    const customerName = decodeURIComponent(req.params.name);
    const { data, error } = await supabase
      .from('service_entries')
      .select('*')
      .ilike('customer_name', sanitize(customerName))
      .order('created_at', { ascending: false });

    if (error) throw error;

    if (!data || data.length === 0) {
      return res.status(404).json({ error: 'Customer not found.' });
    }

    const totalSpent = data.reduce((sum, s) => sum + (s.price || 0), 0);
    const totalPaid = data.reduce((sum, s) => sum + (s.deposit || 0), 0);

    res.json({
      customer_name: data[0].customer_name,
      phone_number: data[0].phone_number,
      total_services: data.length,
      total_spent: totalSpent,
      total_paid: totalPaid,
      balance_due: totalSpent - totalPaid,
      services: data
    });
  } catch (err) {
    console.error('Customer profile error:', err.message);
    res.status(500).json({ error: 'Failed to fetch customer profile.' });
  }
});

// ═══════════════════════════════════════════════════════════════════════════════
// STATS ROUTES
// ═══════════════════════════════════════════════════════════════════════════════

app.get('/api/stats/overview', authMiddleware, async (req, res) => {
  try {
    const { data: all, error } = await supabase
      .from('service_entries')
      .select('status, price, deposit, created_at, service_type');

    if (error) throw error;

    const entries = all || [];
    const totalServices = entries.length;
    const pending = entries.filter(e => e.status === 'pending').length;
    const inProgress = entries.filter(e => e.status === 'in_progress').length;
    const ready = entries.filter(e => e.status === 'ready').length;
    const completed = entries.filter(e => e.status === 'completed').length;
    const delivered = entries.filter(e => e.status === 'delivered').length;
    const totalRevenue = entries.reduce((s, e) => s + (e.price || 0), 0);
    const totalCollected = entries.reduce((s, e) => s + (e.deposit || 0), 0);

    const today = new Date().toISOString().split('T')[0];
    const todayEntries = entries.filter(e => e.created_at && e.created_at.startsWith(today));
    const todayRevenue = todayEntries.reduce((s, e) => s + (e.price || 0), 0);

    res.json({
      total_services: totalServices,
      pending,
      in_progress: inProgress,
      ready,
      completed,
      delivered,
      total_revenue: totalRevenue,
      total_collected: totalCollected,
      balance_due: totalRevenue - totalCollected,
      today_services: todayEntries.length,
      today_revenue: todayRevenue
    });
  } catch (err) {
    console.error('Stats overview error:', err.message);
    res.status(500).json({ error: 'Failed to fetch stats.' });
  }
});

app.get('/api/stats/revenue', authMiddleware, async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('service_entries')
      .select('price, deposit, status, created_at, service_type');

    if (error) throw error;

    const entries = data || [];
    const monthlyRevenue = {};
    const monthlyCollected = {};

    for (const entry of entries) {
      if (!entry.created_at) continue;
      const month = entry.created_at.substring(0, 7);
      monthlyRevenue[month] = (monthlyRevenue[month] || 0) + (entry.price || 0);
      monthlyCollected[month] = (monthlyCollected[month] || 0) + (entry.deposit || 0);
    }

    const byStatus = {};
    for (const entry of entries) {
      const status = entry.status || 'unknown';
      if (!byStatus[status]) byStatus[status] = { count: 0, revenue: 0, collected: 0 };
      byStatus[status].count += 1;
      byStatus[status].revenue += entry.price || 0;
      byStatus[status].collected += entry.deposit || 0;
    }

    const totalRevenue = entries.reduce((s, e) => s + (e.price || 0), 0);
    const totalCollected = entries.reduce((s, e) => s + (e.deposit || 0), 0);

    res.json({
      total_revenue: totalRevenue,
      total_collected: totalCollected,
      balance_due: totalRevenue - totalCollected,
      monthly_revenue: monthlyRevenue,
      monthly_collected: monthlyCollected,
      by_status: byStatus
    });
  } catch (err) {
    console.error('Stats revenue error:', err.message);
    res.status(500).json({ error: 'Failed to fetch revenue stats.' });
  }
});

app.get('/api/stats/services', authMiddleware, async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('service_entries')
      .select('service_type, status, price');

    if (error) throw error;

    const entries = data || [];
    const byType = {};

    for (const entry of entries) {
      const type = entry.service_type || 'unknown';
      if (!byType[type]) byType[type] = { count: 0, revenue: 0, statuses: {} };
      byType[type].count += 1;
      byType[type].revenue += entry.price || 0;
      const status = entry.status || 'unknown';
      byType[type].statuses[status] = (byType[type].statuses[status] || 0) + 1;
    }

    res.json({ by_type: byType, total: entries.length });
  } catch (err) {
    console.error('Stats services error:', err.message);
    res.status(500).json({ error: 'Failed to fetch service stats.' });
  }
});

app.get('/api/stats/pending', authMiddleware, async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('service_entries')
      .select('*')
      .in('status', ['pending', 'in_progress'])
      .order('created_at', { ascending: true });

    if (error) throw error;

    const pending = data || [];
    const totalDeposit = pending.reduce((s, e) => s + (e.deposit || 0), 0);

    res.json({
      count: pending.length,
      total_deposit: totalDeposit,
      entries: pending
    });
  } catch (err) {
    console.error('Stats pending error:', err.message);
    res.status(500).json({ error: 'Failed to fetch pending stats.' });
  }
});

app.get('/api/stats/upcoming', authMiddleware, async (req, res) => {
  try {
    const today = new Date().toISOString().split('T')[0];
    const nextWeek = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString().split('T')[0];

    const { data, error } = await supabase
      .from('service_entries')
      .select('*')
      .in('status', ['ready', 'completed'])
      .gte('estimated_completion', today)
      .lte('estimated_completion', nextWeek)
      .order('estimated_completion', { ascending: true });

    if (error) throw error;

    res.json({
      count: (data || []).length,
      entries: data || []
    });
  } catch (err) {
    console.error('Stats upcoming error:', err.message);
    res.status(500).json({ error: 'Failed to fetch upcoming checkouts.' });
  }
});

// ═══════════════════════════════════════════════════════════════════════════════
// SETTINGS ROUTES
// ═══════════════════════════════════════════════════════════════════════════════

app.get('/api/settings', authMiddleware, async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('settings')
      .select('*')
      .order('key', { ascending: true });

    if (error) throw error;

    const settings = {};
    for (const row of data || []) {
      settings[row.key] = row.value;
    }

    res.json({ data: settings });
  } catch (err) {
    console.error('Get settings error:', err.message);
    res.status(500).json({ error: 'Failed to fetch settings.' });
  }
});

app.put('/api/settings', authMiddleware, requireAdmin, async (req, res) => {
  try {
    const settings = req.body;
    if (!settings || typeof settings !== 'object') {
      return res.status(400).json({ error: 'Invalid settings data.' });
    }

    const rows = [];
    for (const [key, value] of Object.entries(settings)) {
      if (typeof key !== 'string' || !key.trim()) continue;
      rows.push({
        key: sanitize(key),
        value: typeof value === 'string' ? sanitize(value) : JSON.stringify(value),
        updated_at: new Date().toISOString()
      });
    }

    if (rows.length === 0) {
      return res.status(400).json({ error: 'No valid settings provided.' });
    }

    const { error } = await supabase
      .from('settings')
      .up(rows, { onConflict: 'key' });

    if (error) throw error;

    res.json({ message: 'Settings updated.', data: req.body });
  } catch (err) {
    console.error('Update settings error:', err.message);
    res.status(500).json({ error: 'Failed to update settings.' });
  }
});

// ═══════════════════════════════════════════════════════════════════════════════
// SERVICE TYPES ROUTES
// ═══════════════════════════════════════════════════════════════════════════════

app.get('/api/service-types', authMiddleware, async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('service_types')
      .select('*')
      .order('is_default', { ascending: false })
      .order('name', { ascending: true });

    if (error) throw error;

    res.json({ data: data || [] });
  } catch (err) {
    console.error('Get service types error:', err.message);
    res.status(500).json({ error: 'Failed to fetch service types.' });
  }
});

app.post('/api/service-types', authMiddleware, async (req, res) => {
  try {
    const { name } = req.body;
    if (!name || !name.trim()) {
      return res.status(400).json({ error: 'Service type name is required.' });
    }

    const sanitizedName = sanitize(name.trim());

    const { data: existing } = await supabase
      .from('service_types')
      .select('id')
      .ilike('name', sanitizedName)
      .limit(1);

    if (existing && existing.length > 0) {
      return res.status(409).json({ error: 'A service type with this name already exists.' });
    }

    const { data, error } = await supabase
      .from('service_types')
      .insert([{ name: sanitizedName, is_default: false }])
      .select()
      .single();

    if (error) throw error;

    res.status(201).json({ data });
  } catch (err) {
    console.error('Add service type error:', err.message);
    res.status(500).json({ error: 'Failed to add service type.' });
  }
});

app.delete('/api/service-types/:id', authMiddleware, requireAdmin, async (req, res) => {
  try {
    const { data: existing } = await supabase
      .from('service_types')
      .select('id, is_default')
      .eq('id', req.params.id)
      .single();

    if (!existing) {
      return res.status(404).json({ error: 'Service type not found.' });
    }

    if (existing.is_default) {
      return res.status(400).json({ error: 'Cannot delete a default service type.' });
    }

    const { error } = await supabase
      .from('service_types')
      .delete()
      .eq('id', req.params.id);

    if (error) throw error;

    res.json({ message: 'Service type deleted.' });
  } catch (err) {
    console.error('Delete service type error:', err.message);
    res.status(500).json({ error: 'Failed to delete service type.' });
  }
});

// ═══════════════════════════════════════════════════════════════════════════════
// EXPORT ROUTES
// ═══════════════════════════════════════════════════════════════════════════════

app.get('/api/export/csv', authMiddleware, async (req, res) => {
  try {
    const { status, service_type, date_from, date_to } = req.query;

    let query = supabase.from('service_entries').select('*');

    if (status) query = query.eq('status', sanitize(status));
    if (service_type) query = query.eq('service_type', sanitize(service_type));
    if (date_from) query = query.gte('created_at', date_from);
    if (date_to) query = query.lte('created_at', date_to + 'T23:59:59');

    query = query.order('created_at', { ascending: false });

    const { data, error } = await query;
    if (error) throw error;

    const entries = data || [];
    const headers = [
      'ID', 'Customer Name', 'Phone', 'Device Model', 'IMEI',
      'Problem', 'Service Type', 'Status', 'Price', 'Deposit',
      'Estimated Completion', 'Notes', 'Created At'
    ];

    const escapeCSV = (val) => {
      if (val === null || val === undefined) return '';
      const str = String(val);
      if (str.includes(',') || str.includes('"') || str.includes('\n')) {
        return `"${str.replace(/"/g, '""')}"`;
      }
      return str;
    };

    let csv = headers.join(',') + '\n';
    for (const entry of entries) {
      csv += [
        entry.id, entry.customer_name, entry.phone_number, entry.device_model,
        entry.device_imei, entry.problem_description, entry.service_type,
        entry.status, entry.price, entry.deposit, entry.estimated_completion,
        entry.notes, entry.created_at
      ].map(escapeCSV).join(',') + '\n';
    }

    res.setHeader('Content-Type', 'text/csv');
    res.setHeader('Content-Disposition', `attachment; filename="citymobile_export_${new Date().toISOString().split('T')[0]}.csv"`);
    res.send(csv);
  } catch (err) {
    console.error('Export CSV error:', err.message);
    res.status(500).json({ error: 'Failed to export CSV.' });
  }
});

app.get('/api/export/print', authMiddleware, async (req, res) => {
  try {
    const { status, date_from, date_to } = req.query;

    let query = supabase.from('service_entries').select('*');

    if (status) query = query.eq('status', sanitize(status));
    if (date_from) query = query.gte('created_at', date_from);
    if (date_to) query = query.lte('created_at', date_to + 'T23:59:59');

    query = query.order('created_at', { ascending: false });

    const { data, error } = await query;
    if (error) throw error;

    const entries = data || [];
    const totalRevenue = entries.reduce((s, e) => s + (e.price || 0), 0);
    const totalCollected = entries.reduce((s, e) => s + (e.deposit || 0), 0);

    res.json({
      generated_at: new Date().toISOString(),
      total_entries: entries.length,
      total_revenue: totalRevenue,
      total_collected: totalCollected,
      balance_due: totalRevenue - totalCollected,
      entries: entries.map(e => ({
        id: e.id,
        customer_name: e.customer_name,
        phone_number: e.phone_number,
        device_model: e.device_model,
        device_imei: e.device_imei,
        problem_description: e.problem_description,
        service_type: e.service_type,
        status: e.status,
        price: e.price,
        deposit: e.deposit,
        estimated_completion: e.estimated_completion,
        notes: e.notes,
        created_at: e.created_at
      }))
    });
  } catch (err) {
    console.error('Export print error:', err.message);
    res.status(500).json({ error: 'Failed to generate print data.' });
  }
});

// ═══════════════════════════════════════════════════════════════════════════════
// HEALTH & ERROR HANDLING
// ═══════════════════════════════════════════════════════════════════════════════

app.get('/api/health', (_req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

app.use((_req, res) => {
  res.status(404).json({ error: 'Route not found.' });
});

app.use((err, _req, res, _next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({ error: 'Internal server error.' });
});

app.listen(PORT, () => {
  console.log(`City Mobile Service API running on port ${PORT}`);
  console.log(`Health check: http://localhost:${PORT}/api/health`);
});
