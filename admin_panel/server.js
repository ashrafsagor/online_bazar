const path = require('path');
const crypto = require('crypto');
require('dotenv').config({ path: path.join(__dirname, '.env') });

const express = require('express');
const { createClient } = require('@supabase/supabase-js');

const app = express();
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

function cleanEnv(val) {
  return String(val || '').trim().replace(/^['"]+|['"]+$/g, '').trim();
}

const SUPABASE_URL = cleanEnv(process.env.SUPABASE_URL);
const SUPABASE_ANON_KEY = cleanEnv(process.env.SUPABASE_ANON_KEY);
const SUPABASE_SERVICE_ROLE_KEY = cleanEnv(process.env.SUPABASE_SERVICE_ROLE_KEY);

const ADMIN_EMAIL = (process.env.ADMIN_EMAIL || 'admin@onlinebazar.bd').trim().toLowerCase();
const ADMIN_PASSWORD = (process.env.ADMIN_PASSWORD || 'admin123').trim();
const SESSION_SECRET = (process.env.ADMIN_SESSION_SECRET || 'online_bazar_secret').trim();

const activeKey = SUPABASE_SERVICE_ROLE_KEY || SUPABASE_ANON_KEY;
const hasServiceKey = Boolean(SUPABASE_SERVICE_ROLE_KEY);

function makeClient(key) {
  if (!SUPABASE_URL || !key) return null;
  return createClient(SUPABASE_URL, key, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
}

const supabase = makeClient(activeKey);
const anonSupabase = makeClient(SUPABASE_ANON_KEY);

const DEFAULT_POLICIES = [
  {
    id: 'default-1',
    code: 'SEL-01',
    target_role: 'seller',
    title: 'Fake or Counterfeit Products',
    description: 'Selling counterfeit, expired, damaged, or illegal products is strictly prohibited.',
    severity: 'critical',
  },
  {
    id: 'default-2',
    code: 'SEL-02',
    target_role: 'seller',
    title: 'Misleading Product Listing',
    description: 'Product photos, prices, weights, and descriptions must accurately match the delivered item.',
    severity: 'high',
  },
  {
    id: 'default-3',
    code: 'SEL-03',
    target_role: 'seller',
    title: 'Repeated Order Cancellation / Non-Delivery',
    description: 'Repeatedly failing to ship confirmed orders or delaying dispatch without valid cause.',
    severity: 'high',
  },
  {
    id: 'default-4',
    code: 'CUS-01',
    target_role: 'customer',
    title: 'Fake COD Orders / Parcel Refusal',
    description: 'Placing fake Cash-on-Delivery orders or repeatedly refusing parcels at the doorstep.',
    severity: 'high',
  },
  {
    id: 'default-5',
    code: 'CUS-02',
    target_role: 'customer',
    title: 'Spamming or Fraudulent Activity',
    description: 'Creating fake reviews, abusing vouchers, or attempting payment fraud.',
    severity: 'critical',
  },
  {
    id: 'default-6',
    code: 'GEN-01',
    target_role: 'both',
    title: 'Abusive Behavior or Harassment',
    description: 'Harassing, threatening, or using abusive language toward customers, sellers, or riders.',
    severity: 'critical',
  },
];

const DEMO_SELLERS = [
  {
    id: 'demo-seller-1',
    fullName: 'Kamal Hossain',
    email: 'kamal@techzonebd.com',
    phone: '+880 1711-223344',
    shopName: 'TechZone BD',
    vendorCode: '#VND-8821',
    shopStatus: 'approved',
    productCount: 14,
    isBlocked: false,
    blockReason: '',
    createdAt: new Date().toISOString(),
  },
  {
    id: 'demo-seller-2',
    fullName: 'Tanvir Rahman',
    email: 'tanvir@rajshahifresh.com',
    phone: '+880 1819-556677',
    shopName: 'Rajshahi Fresh',
    vendorCode: '#VND-4410',
    shopStatus: 'approved',
    productCount: 8,
    isBlocked: false,
    blockReason: '',
    createdAt: new Date().toISOString(),
  },
];

const DEMO_CUSTOMERS = [
  {
    id: 'demo-cust-1',
    fullName: 'Rahim Ahmed',
    email: 'rahim.ahmed@gmail.com',
    phone: '01712345678',
    address: 'House 14, Road 5, Dhanmondi, Dhaka',
    orderCount: 5,
    totalSpent: 4850,
    isBlocked: false,
    blockReason: '',
    createdAt: new Date().toISOString(),
  },
  {
    id: 'demo-cust-2',
    fullName: 'Nusrat Jahan',
    email: 'nusrat.j@gmail.com',
    phone: '01911223344',
    address: 'Uttara Sector 7, Dhaka',
    orderCount: 2,
    totalSpent: 1620,
    isBlocked: true,
    blockReason: '[CUS-01] Fake COD Orders / Parcel Refusal',
    createdAt: new Date().toISOString(),
  },
];

function createAdminToken(email) {
  const expiresAt = Date.now() + 24 * 60 * 60 * 1000; // 24 hours
  const payload = `${email}|${expiresAt}`;
  const signature = crypto
    .createHmac('sha256', SESSION_SECRET)
    .update(payload)
    .digest('hex');
  return Buffer.from(`${payload}|${signature}`).toString('base64url');
}

function verifyAdminToken(token) {
  if (!token) return false;
  try {
    const decoded = Buffer.from(token, 'base64url').toString('utf8');
    const [email, expiresStr, signature] = decoded.split('|');
    if (!email || !expiresStr || !signature) return false;
    if (Date.now() > Number(expiresStr)) return false;

    const expectedSig = crypto
      .createHmac('sha256', SESSION_SECRET)
      .update(`${email}|${expiresStr}`)
      .digest('hex');

    return crypto.timingSafeEqual(
      Buffer.from(signature),
      Buffer.from(expectedSig)
    );
  } catch (_) {
    return false;
  }
}

function requireAdmin(req, res, next) {
  const authHeader = req.headers.authorization || '';
  const token = authHeader.startsWith('Bearer ') ? authHeader.slice(7).trim() : '';
  if (!verifyAdminToken(token)) {
    return res.status(401).json({ error: 'Unauthorized admin session. Please log in again.' });
  }
  next();
}

// 1. Admin Login
app.post('/api/login', (req, res) => {
  const email = String(req.body.email || '').trim().toLowerCase();
  const password = String(req.body.password || '').trim();

  if (email !== ADMIN_EMAIL || password !== ADMIN_PASSWORD) {
    return res.status(401).json({ error: 'Invalid admin email or password.' });
  }

  return res.json({
    token: createAdminToken(email),
    email: ADMIN_EMAIL,
    hasServiceKey,
  });
});

// 2. Dashboard Data (Sellers, Customers, Stats, Policies)
app.get('/api/overview', requireAdmin, async (_req, res) => {
  if (!supabase) {
    return res.status(500).json({ error: 'SUPABASE_URL or key missing in admin_panel/.env' });
  }

  try {
    let clientToUse = supabase;
    let invalidServiceKey = false;

    let [profilesRes, shopsRes, productsRes, ordersRes, policiesRes] = await Promise.all([
      clientToUse.from('profiles').select('*').order('created_at', { ascending: false }),
      clientToUse.from('shops').select('*'),
      clientToUse.from('products').select('id, seller_id, shop_id, is_active'),
      clientToUse.from('orders').select('id, buyer_id, total_amount, status'),
      clientToUse.from('platform_policies').select('*').order('code', { ascending: true }),
    ]);

    // If SUPABASE_SERVICE_ROLE_KEY is invalid or from another project, gracefully fall back to ANON_KEY
    if (
      profilesRes.error &&
      hasServiceKey &&
      anonSupabase &&
      String(profilesRes.error.message || '').toLowerCase().includes('invalid api key')
    ) {
      invalidServiceKey = true;
      clientToUse = anonSupabase;
      [profilesRes, shopsRes, productsRes, ordersRes, policiesRes] = await Promise.all([
        clientToUse.from('profiles').select('*').order('created_at', { ascending: false }),
        clientToUse.from('shops').select('*'),
        clientToUse.from('products').select('id, seller_id, shop_id, is_active'),
        clientToUse.from('orders').select('id, buyer_id, total_amount, status'),
        clientToUse.from('platform_policies').select('*').order('code', { ascending: true }),
      ]);
    }

    if (profilesRes.error) {
      const msg = profilesRes.error.message || '';
      if (msg.includes('Could not find the table') || msg.includes('relation')) {
        const blockedDemo =
          DEMO_SELLERS.filter((s) => s.isBlocked).length +
          DEMO_CUSTOMERS.filter((c) => c.isBlocked).length;
        return res.json({
          hasServiceKey: hasServiceKey && !invalidServiceKey,
          invalidServiceKey,
          supabaseUrl: SUPABASE_URL,
          schemaMissing: true,
          migrationMissing: true,
          stats: {
            totalSellers: DEMO_SELLERS.length,
            totalCustomers: DEMO_CUSTOMERS.length,
            blockedUsers: blockedDemo,
            totalProducts: 6,
            totalOrders: 7,
          },
          sellers: DEMO_SELLERS,
          customers: DEMO_CUSTOMERS,
          policies: DEFAULT_POLICIES,
        });
      }
      return res.status(500).json({ error: msg });
    }

    const profiles = profilesRes.data || [];
    const shops = shopsRes.data || [];
    const products = productsRes.data || [];
    const orders = ordersRes.data || [];
    const policies =
      !policiesRes.error && Array.isArray(policiesRes.data) && policiesRes.data.length > 0
        ? policiesRes.data
        : DEFAULT_POLICIES;

    const migrationMissing =
      profiles.length > 0 && !Object.prototype.hasOwnProperty.call(profiles[0], 'is_blocked');

    const shopByOwner = new Map();
    for (const s of shops) {
      if (s.owner_id) shopByOwner.set(s.owner_id, s);
    }

    const productCountBySeller = new Map();
    for (const p of products) {
      if (p.seller_id) {
        productCountBySeller.set(p.seller_id, (productCountBySeller.get(p.seller_id) || 0) + 1);
      }
    }

    const orderStatsByBuyer = new Map();
    for (const o of orders) {
      if (!o.buyer_id) continue;
      const cur = orderStatsByBuyer.get(o.buyer_id) || { count: 0, spent: 0 };
      cur.count += 1;
      if (o.status !== 'cancelled') {
        cur.spent += Number(o.total_amount || 0);
      }
      orderStatsByBuyer.set(o.buyer_id, cur);
    }

    const sellers = [];
    const customers = [];

    for (const user of profiles) {
      if (user.role === 'admin') continue;
      const isBlocked = Boolean(user.is_blocked);
      const blockReason = user.block_reason || '';

      if (user.role === 'seller') {
        const shop = shopByOwner.get(user.id);
        sellers.push({
          id: user.id,
          fullName: user.full_name || 'Unnamed Seller',
          email: user.email || '',
          phone: (shop && shop.phone) || user.phone || '—',
          shopName: (shop && shop.name) || `${user.full_name || 'Seller'} Store`,
          vendorCode: (shop && shop.vendor_code) || '—',
          shopStatus: (shop && shop.status) || 'approved',
          productCount: productCountBySeller.get(user.id) || 0,
          isBlocked,
          blockReason,
          createdAt: user.created_at,
        });
      } else {
        const ord = orderStatsByBuyer.get(user.id) || { count: 0, spent: 0 };
        customers.push({
          id: user.id,
          fullName: user.full_name || 'Unnamed Customer',
          email: user.email || '',
          phone: user.phone || '—',
          address: user.address || '—',
          orderCount: ord.count,
          totalSpent: ord.spent,
          isBlocked,
          blockReason,
          createdAt: user.created_at,
        });
      }
    }

    const blockedCount =
      sellers.filter((s) => s.isBlocked).length + customers.filter((c) => c.isBlocked).length;

    return res.json({
      hasServiceKey: hasServiceKey && !invalidServiceKey,
      invalidServiceKey,
      supabaseUrl: SUPABASE_URL,
      migrationMissing,
      stats: {
        totalSellers: sellers.length,
        totalCustomers: customers.length,
        blockedUsers: blockedCount,
        totalProducts: products.length,
        totalOrders: orders.length,
      },
      sellers,
      customers,
      policies,
    });
  } catch (err) {
    return res.status(500).json({ error: err.message || 'Failed to load dashboard overview.' });
  }
});

// 3. Block or Unblock Seller / Customer
app.post('/api/users/:id/block', requireAdmin, async (req, res) => {
  const userId = req.params.id;
  const isBlocked = Boolean(req.body.isBlocked);
  const reason = isBlocked
    ? String(req.body.reason || 'Violation of Marketplace Policy').trim()
    : '';

  // Support instant testing on Demo Preview rows before SQL schema is executed
  if (userId.startsWith('demo-')) {
    const target =
      DEMO_SELLERS.find((s) => s.id === userId) ||
      DEMO_CUSTOMERS.find((c) => c.id === userId);
    if (!target) return res.status(404).json({ error: 'Demo user not found.' });
    target.isBlocked = isBlocked;
    target.blockReason = reason;
    if (target.shopStatus) {
      target.shopStatus = isBlocked ? 'suspended' : 'approved';
    }
    return res.json({ success: true, demo: true, user: target });
  }

  if (!hasServiceKey) {
    return res.status(400).json({
      error:
        'SUPABASE_SERVICE_ROLE_KEY is empty in admin_panel/.env! Paste your Supabase service_role secret key and restart the server to block/unblock live users.',
    });
  }

  try {
    const { data: updatedProfile, error: updateErr } = await supabase
      .from('profiles')
      .update({
        is_blocked: isBlocked,
        block_reason: reason,
        blocked_at: isBlocked ? new Date().toISOString() : null,
        updated_at: new Date().toISOString(),
      })
      .eq('id', userId)
      .select()
      .maybeSingle();

    if (updateErr) {
      return res.status(400).json({
        error: updateErr.message.includes('is_blocked')
          ? 'Please run supabase/admin_block_migration.sql in Supabase SQL Editor first!'
          : updateErr.message,
      });
    }

    if (!updatedProfile) {
      return res.status(404).json({ error: 'User profile not found.' });
    }

    // Ensure seller shop & products reflect the block state immediately
    if (updatedProfile.role === 'seller') {
      await Promise.all([
        supabase
          .from('shops')
          .update({ status: isBlocked ? 'suspended' : 'approved' })
          .eq('owner_id', userId),
        supabase
          .from('products')
          .update({ is_active: !isBlocked, updated_at: new Date().toISOString() })
          .eq('seller_id', userId),
      ]);
    }

    return res.json({
      success: true,
      user: updatedProfile,
    });
  } catch (err) {
    return res.status(500).json({ error: err.message || 'Failed to update block status.' });
  }
});

// 4. Add a new Platform Policy Rule
app.post('/api/policies', requireAdmin, async (req, res) => {
  if (!hasServiceKey) {
    return res.status(400).json({
      error: 'SUPABASE_SERVICE_ROLE_KEY is required in admin_panel/.env to save new policies.',
    });
  }

  const code = String(req.body.code || '').trim().toUpperCase();
  const target_role = String(req.body.target_role || 'both').trim();
  const title = String(req.body.title || '').trim();
  const description = String(req.body.description || '').trim();
  const severity = String(req.body.severity || 'high').trim();

  if (!code || !title || !description) {
    return res.status(400).json({ error: 'Policy code, title, and description are required.' });
  }

  const { data, error } = await supabase
    .from('platform_policies')
    .insert({ code, target_role, title, description, severity })
    .select()
    .single();

  if (error) {
    return res.status(400).json({ error: error.message });
  }
  return res.json({ success: true, policy: data });
});

// 5. Fallback to SPA index.html
app.get('*', (_req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

if (require.main === module) {
  const PORT = process.env.PORT || 3000;
  app.listen(PORT, () => {
    console.log(`\n====================================================`);
    console.log(` Online Bazar Admin Panel running at:`);
    console.log(` -> http://localhost:${PORT}`);
    console.log(` Service Role Key configured: ${hasServiceKey ? 'YES' : 'NO (Read-Only until added to .env)'}`);
    console.log(`====================================================\n`);
  });
}

module.exports = app;
