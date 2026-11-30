// Cloudflare Pages Function — Handles all /api/* routes for Online Bazar Admin Panel
// Uses Web Standards (fetch + Web Crypto API) so it runs 24/7 free on Cloudflare Edge.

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

function cleanEnv(val) {
  return String(val || '').trim().replace(/^['"]+|['"]+$/g, '').trim();
}

function jsonResponse(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8' },
  });
}

function toBase64Url(str) {
  const bytes = new TextEncoder().encode(str);
  let binary = '';
  for (const b of bytes) binary += String.fromCharCode(b);
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

function fromBase64Url(b64) {
  const padded = b64.replace(/-/g, '+').replace(/_/g, '/');
  const binary = atob(padded);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return new TextDecoder().decode(bytes);
}

async function hmacHex(secret, message) {
  const key = await crypto.subtle.importKey(
    'raw',
    new TextEncoder().encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign']
  );
  const sig = await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(message));
  return [...new Uint8Array(sig)].map((b) => b.toString(16).padStart(2, '0')).join('');
}

async function createAdminToken(email, secret) {
  const expiresAt = Date.now() + 24 * 60 * 60 * 1000;
  const payload = `${email}|${expiresAt}`;
  const sig = await hmacHex(secret, payload);
  return toBase64Url(`${payload}|${sig}`);
}

async function verifyAdminToken(token, secret) {
  if (!token) return false;
  try {
    const decoded = fromBase64Url(token);
    const [email, expiresStr, sig] = decoded.split('|');
    if (!email || !expiresStr || !sig) return false;
    if (Date.now() > Number(expiresStr)) return false;
    const expected = await hmacHex(secret, `${email}|${expiresStr}`);
    if (sig.length !== expected.length) return false;
    let diff = 0;
    for (let i = 0; i < sig.length; i++) {
      diff |= sig.charCodeAt(i) ^ expected.charCodeAt(i);
    }
    return diff === 0;
  } catch (_) {
    return false;
  }
}

function supabaseHeaders(apiKey, extra = {}) {
  const headers = {
    apikey: apiKey,
    'Content-Type': 'application/json',
    ...extra,
  };
  if (apiKey && !apiKey.startsWith('sb_')) {
    headers.Authorization = `Bearer ${apiKey}`;
  }
  return headers;
}

async function sbFetch(baseUrl, apiKey, pathAndQuery, options = {}) {
  const res = await fetch(`${baseUrl}/rest/v1/${pathAndQuery}`, {
    ...options,
    headers: supabaseHeaders(apiKey, options.headers || {}),
  });
  const text = await res.text();
  let data = null;
  try {
    data = text ? JSON.parse(text) : null;
  } catch (_) {
    data = { message: text };
  }
  return { ok: res.ok, status: res.status, data };
}

export async function onRequest(context) {
  const { request, env } = context;
  const url = new URL(request.url);
  const path = url.pathname.replace(/\/+$/, '');
  const method = request.method.toUpperCase();

  const SUPABASE_URL = cleanEnv(env.SUPABASE_URL);
  const SUPABASE_ANON_KEY = cleanEnv(env.SUPABASE_ANON_KEY);
  const SUPABASE_SERVICE_ROLE_KEY = cleanEnv(env.SUPABASE_SERVICE_ROLE_KEY);
  const ADMIN_EMAIL = cleanEnv(env.ADMIN_EMAIL || 'admin@onlinebazar.bd').toLowerCase();
  const ADMIN_PASSWORD = cleanEnv(env.ADMIN_PASSWORD || 'admin123');
  const SESSION_SECRET = cleanEnv(env.ADMIN_SESSION_SECRET || 'online_bazar_secret');

  const hasServiceKey = Boolean(SUPABASE_SERVICE_ROLE_KEY);
  const activeKey = SUPABASE_SERVICE_ROLE_KEY || SUPABASE_ANON_KEY;

  // 1. POST /api/login
  if (path === '/api/login' && method === 'POST') {
    const body = await request.json().catch(() => ({}));
    const email = String(body.email || '').trim().toLowerCase();
    const password = String(body.password || '').trim();

    if (email !== ADMIN_EMAIL || password !== ADMIN_PASSWORD) {
      return jsonResponse({ error: 'Invalid admin email or password.' }, 401);
    }

    const token = await createAdminToken(email, SESSION_SECRET);
    return jsonResponse({ token, email: ADMIN_EMAIL, hasServiceKey });
  }

  // Auth Guard for all other /api/* routes
  const authHeader = request.headers.get('Authorization') || '';
  const token = authHeader.startsWith('Bearer ') ? authHeader.slice(7).trim() : '';
  const isValid = await verifyAdminToken(token, SESSION_SECRET);
  if (!isValid) {
    return jsonResponse({ error: 'Unauthorized admin session. Please log in again.' }, 401);
  }

  if (!SUPABASE_URL || !activeKey) {
    return jsonResponse(
      { error: 'SUPABASE_URL or API key is missing in Cloudflare Pages Environment Variables.' },
      500
    );
  }

  // 2. GET /api/overview
  if (path === '/api/overview' && method === 'GET') {
    let keyToUse = activeKey;
    let invalidServiceKey = false;

    const loadAll = (key) =>
      Promise.all([
        sbFetch(SUPABASE_URL, key, 'profiles?select=*&order=created_at.desc'),
        sbFetch(SUPABASE_URL, key, 'shops?select=*'),
        sbFetch(SUPABASE_URL, key, 'products?select=id,seller_id,shop_id,is_active'),
        sbFetch(SUPABASE_URL, key, 'orders?select=id,buyer_id,total_amount,status'),
        sbFetch(SUPABASE_URL, key, 'platform_policies?select=*&order=code.asc'),
      ]);

    let [profilesRes, shopsRes, productsRes, ordersRes, policiesRes] = await loadAll(keyToUse);

    if (
      !profilesRes.ok &&
      hasServiceKey &&
      SUPABASE_ANON_KEY &&
      String(profilesRes.data?.message || '').toLowerCase().includes('invalid api key')
    ) {
      invalidServiceKey = true;
      keyToUse = SUPABASE_ANON_KEY;
      [profilesRes, shopsRes, productsRes, ordersRes, policiesRes] = await loadAll(keyToUse);
    }

    if (!profilesRes.ok) {
      return jsonResponse(
        { error: profilesRes.data?.message || 'Failed to load profiles from Supabase.' },
        500
      );
    }

    const profiles = Array.isArray(profilesRes.data) ? profilesRes.data : [];
    const shops = shopsRes.ok && Array.isArray(shopsRes.data) ? shopsRes.data : [];
    const products = productsRes.ok && Array.isArray(productsRes.data) ? productsRes.data : [];
    const orders = ordersRes.ok && Array.isArray(ordersRes.data) ? ordersRes.data : [];
    const policies =
      policiesRes.ok && Array.isArray(policiesRes.data) && policiesRes.data.length > 0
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
      if (o.status !== 'cancelled') cur.spent += Number(o.total_amount || 0);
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

    return jsonResponse({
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
  }

  // 3. POST /api/users/:id/block
  const blockMatch = path.match(/^\/api\/users\/([^/]+)\/block$/);
  if (blockMatch && method === 'POST') {
    if (!hasServiceKey) {
      return jsonResponse(
        { error: 'SUPABASE_SERVICE_ROLE_KEY is required in Cloudflare Environment Variables.' },
        400
      );
    }

    const userId = decodeURIComponent(blockMatch[1]);
    const body = await request.json().catch(() => ({}));
    const isBlocked = Boolean(body.isBlocked);
    const reason = isBlocked
      ? String(body.reason || 'Violation of Marketplace Policy').trim()
      : '';

    const updateRes = await sbFetch(
      SUPABASE_URL,
      SUPABASE_SERVICE_ROLE_KEY,
      `profiles?id=eq.${encodeURIComponent(userId)}`,
      {
        method: 'PATCH',
        headers: { Prefer: 'return=representation' },
        body: JSON.stringify({
          is_blocked: isBlocked,
          block_reason: reason,
          blocked_at: isBlocked ? new Date().toISOString() : null,
          updated_at: new Date().toISOString(),
        }),
      }
    );

    if (!updateRes.ok) {
      return jsonResponse({ error: updateRes.data?.message || 'Failed to update user.' }, 400);
    }

    const updatedProfile = Array.isArray(updateRes.data) ? updateRes.data[0] : updateRes.data;
    if (!updatedProfile) {
      return jsonResponse({ error: 'User profile not found.' }, 404);
    }

    if (updatedProfile.role === 'seller') {
      await Promise.all([
        sbFetch(
          SUPABASE_URL,
          SUPABASE_SERVICE_ROLE_KEY,
          `shops?owner_id=eq.${encodeURIComponent(userId)}`,
          {
            method: 'PATCH',
            body: JSON.stringify({ status: isBlocked ? 'suspended' : 'approved' }),
          }
        ),
        sbFetch(
          SUPABASE_URL,
          SUPABASE_SERVICE_ROLE_KEY,
          `products?seller_id=eq.${encodeURIComponent(userId)}`,
          {
            method: 'PATCH',
            body: JSON.stringify({
              is_active: !isBlocked,
              updated_at: new Date().toISOString(),
            }),
          }
        ),
      ]);
    }

    return jsonResponse({ success: true, user: updatedProfile });
  }

  // 4. POST /api/policies
  if (path === '/api/policies' && method === 'POST') {
    if (!hasServiceKey) {
      return jsonResponse(
        { error: 'SUPABASE_SERVICE_ROLE_KEY is required in Cloudflare Environment Variables.' },
        400
      );
    }

    const body = await request.json().catch(() => ({}));
    const code = String(body.code || '').trim().toUpperCase();
    const target_role = String(body.target_role || 'both').trim();
    const title = String(body.title || '').trim();
    const description = String(body.description || '').trim();
    const severity = String(body.severity || 'high').trim();

    if (!code || !title || !description) {
      return jsonResponse({ error: 'Policy code, title, and description are required.' }, 400);
    }

    const insertRes = await sbFetch(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, 'platform_policies', {
      method: 'POST',
      headers: { Prefer: 'return=representation' },
      body: JSON.stringify({ code, target_role, title, description, severity }),
    });

    if (!insertRes.ok) {
      return jsonResponse({ error: insertRes.data?.message || 'Failed to save policy.' }, 400);
    }

    const policy = Array.isArray(insertRes.data) ? insertRes.data[0] : insertRes.data;
    return jsonResponse({ success: true, policy });
  }

  return jsonResponse({ error: 'Not Found' }, 404);
}
