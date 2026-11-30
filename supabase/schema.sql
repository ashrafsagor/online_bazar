-- ============================================================================
-- ONLINE BAZAR - MULTI-VENDOR E-COMMERCE DATABASE & STORAGE SCHEMA
-- Run this entire script inside: Supabase Dashboard -> SQL Editor -> New Query
-- ============================================================================

-- Enable UUID generation extension
create extension if not exists "pgcrypto";

-- ============================================================================
-- 1. PROFILES TABLE (Linked to Supabase Auth Users)
-- ============================================================================
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  full_name text not null default '',
  phone text default '',
  role text not null default 'customer' check (role in ('customer', 'seller', 'admin')),
  avatar_url text default '',
  address text default 'House 14, Road 5, Dhanmondi, Dhaka',
  is_blocked boolean not null default false,
  block_reason text not null default '',
  blocked_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles add column if not exists is_blocked boolean not null default false;
alter table public.profiles add column if not exists block_reason text not null default '';
alter table public.profiles add column if not exists blocked_at timestamptz;

-- ============================================================================
-- 2. SHOPS TABLE (Multi-Vendor Stores owned by Sellers)
-- ============================================================================
create table if not exists public.shops (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references public.profiles(id) on delete cascade,
  name text not null,
  tagline text default '',
  vendor_code text not null unique,
  primary_category text default 'Groceries',
  phone text default '',
  description text default '',
  logo_url text default '',
  banner_url text default '',
  location text not null default 'Dhaka Center',
  status text not null default 'approved' check (status in ('pending', 'approved', 'suspended')),
  is_verified boolean not null default true,
  rating numeric(2,1) not null default 4.8,
  created_at timestamptz not null default now()
);

-- Idempotent migration for existing databases adding shop branding & contact fields
alter table public.shops add column if not exists tagline text default '';
alter table public.shops add column if not exists primary_category text default 'Groceries';
alter table public.shops add column if not exists phone text default '';
alter table public.shops add column if not exists banner_url text default '';

-- ============================================================================
-- 3. CATEGORIES TABLE
-- ============================================================================
create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text not null unique,
  icon_name text not null default 'category',
  sort_order int not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- ============================================================================
-- 4. PRODUCTS TABLE (Matches Seller Hub & Customer Home Screen)
-- ============================================================================
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid references public.shops(id) on delete cascade,
  seller_id uuid references public.profiles(id) on delete set null,
  category_id uuid references public.categories(id) on delete set null,
  category_name text not null default 'Electronics',
  shop_name text not null default 'Online Bazar Official',
  title text not null,
  sku text default '',
  description text not null default '',
  price numeric(12,2) not null check (price >= 0),
  strike_price numeric(12,2) check (strike_price is null or strike_price >= 0),
  stock int not null default 1 check (stock >= 0),
  unit text not null default '1 pc',
  image_url text not null default '',
  rating numeric(2,1) not null default 4.8,
  review_count int not null default 12,
  fast_dispatch boolean not null default true,
  cod_allowed boolean not null default true,
  is_featured boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ============================================================================
-- 5. FAVORITES / WISHLIST TABLE
-- ============================================================================
create table if not exists public.favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, product_id)
);

-- ============================================================================
-- 6. CART ITEMS TABLE
-- ============================================================================
create table if not exists public.cart_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  quantity int not null default 1 check (quantity > 0),
  created_at timestamptz not null default now(),
  unique (user_id, product_id)
);

-- ============================================================================
-- 6. ORDERS & ORDER ITEMS TABLES (Customer Checkout & Seller Recent Orders)
-- ============================================================================
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique,
  buyer_id uuid not null references public.profiles(id) on delete cascade,
  shop_id uuid references public.shops(id) on delete set null,
  subtotal numeric(12,2) not null default 0,
  delivery_fee numeric(12,2) not null default 60,
  discount numeric(12,2) not null default 0,
  total_amount numeric(12,2) not null check (total_amount >= 0),
  payment_method text not null default 'COD' check (payment_method in ('COD', 'bKash', 'SSLCommerz')),
  payment_status text not null default 'pending' check (payment_status in ('pending', 'paid', 'failed')),
  status text not null default 'pending' check (status in ('pending', 'processing', 'shipped', 'delivered', 'cancelled')),
  delivery_address text not null,
  recipient_name text not null default '',
  recipient_phone text not null default '',
  notes text default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Idempotent migration for existing databases adding order recipient_name
alter table public.orders add column if not exists recipient_name text not null default '';

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  seller_id uuid references public.profiles(id) on delete set null,
  shop_id uuid references public.shops(id) on delete set null,
  product_title text not null,
  product_image text not null default '',
  unit_price numeric(12,2) not null check (unit_price >= 0),
  quantity int not null default 1 check (quantity > 0),
  line_total numeric(12,2) not null check (line_total >= 0),
  created_at timestamptz not null default now()
);

-- ============================================================================
-- 7. AUTO-CREATE PROFILE & SELLER SHOP ON SIGNUP (TRIGGER)
-- ============================================================================
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role text;
  v_name text;
  v_vendor_code text;
begin
  v_role := coalesce(new.raw_user_meta_data->>'role', 'customer');
  if v_role not in ('customer', 'seller', 'admin') then
    v_role := 'customer';
  end if;

  v_name := coalesce(
    nullif(trim(new.raw_user_meta_data->>'full_name'), ''),
    split_part(new.email, '@', 1)
  );

  insert into public.profiles (id, email, full_name, role)
  values (new.id, coalesce(new.email, ''), v_name, v_role)
  on conflict (id) do update
    set email = excluded.email,
        full_name = coalesce(nullif(excluded.full_name, ''), public.profiles.full_name),
        role = coalesce(excluded.role, public.profiles.role);

  -- Automatically provision an approved shop for every seller
  if v_role = 'seller' then
    v_vendor_code := '#VND-' || upper(substr(replace(new.id::text, '-', ''), 1, 4));
    insert into public.shops (owner_id, name, vendor_code, location, status, is_verified)
    values (
      new.id,
      v_name || ' Store',
      v_vendor_code,
      'Dhaka Center',
      'approved',
      true
    )
    on conflict (vendor_code) do nothing;
  end if;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Backfill existing auth.users into profiles & shops (if any user already signed up)
insert into public.profiles (id, email, full_name, role)
select
  u.id,
  coalesce(u.email, ''),
  coalesce(nullif(trim(u.raw_user_meta_data->>'full_name'), ''), split_part(u.email, '@', 1)),
  case
    when u.raw_user_meta_data->>'role' in ('customer', 'seller', 'admin')
      then u.raw_user_meta_data->>'role'
    else 'customer'
  end
from auth.users u
on conflict (id) do nothing;

insert into public.shops (owner_id, name, vendor_code, location, status, is_verified)
select
  p.id,
  p.full_name || ' Store',
  '#VND-' || upper(substr(replace(p.id::text, '-', ''), 1, 4)),
  'Dhaka Center',
  'approved',
  true
from public.profiles p
where p.role = 'seller'
on conflict (vendor_code) do nothing;

-- ============================================================================
-- 8. ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================
alter table public.profiles enable row level security;
alter table public.shops enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.favorites enable row level security;
alter table public.cart_items enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;

-- Profiles Policies
drop policy if exists "Public profiles are viewable by everyone" on public.profiles;
create policy "Public profiles are viewable by everyone"
  on public.profiles for select using (true);

drop policy if exists "Users can insert own profile" on public.profiles;
create policy "Users can insert own profile"
  on public.profiles for insert with check (auth.uid() = id);

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
  on public.profiles for update using (auth.uid() = id);

-- Shops Policies
drop policy if exists "Shops are viewable by everyone" on public.shops;
create policy "Shops are viewable by everyone"
  on public.shops for select using (true);

drop policy if exists "Authenticated users can create own shop" on public.shops;
create policy "Authenticated users can create own shop"
  on public.shops for insert to authenticated with check (auth.uid() = owner_id);

drop policy if exists "Shop owners can update own shop" on public.shops;
create policy "Shop owners can update own shop"
  on public.shops for update to authenticated using (auth.uid() = owner_id);

-- Categories Policies
drop policy if exists "Categories are viewable by everyone" on public.categories;
create policy "Categories are viewable by everyone"
  on public.categories for select using (true);

-- Products Policies
drop policy if exists "Products are viewable by everyone" on public.products;
create policy "Products are viewable by everyone"
  on public.products for select using (true);

drop policy if exists "Authenticated users can insert products" on public.products;
create policy "Authenticated users can insert products"
  on public.products for insert to authenticated
  with check (auth.uid() = seller_id or seller_id is null);

drop policy if exists "Sellers can update own products" on public.products;
create policy "Sellers can update own products"
  on public.products for update to authenticated
  using (auth.uid() = seller_id);

drop policy if exists "Sellers can delete own products" on public.products;
create policy "Sellers can delete own products"
  on public.products for delete to authenticated
  using (auth.uid() = seller_id);

-- Favorites Policies
drop policy if exists "Users can manage own favorites" on public.favorites;
create policy "Users can manage own favorites"
  on public.favorites for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Cart Items Policies
drop policy if exists "Users can manage own cart" on public.cart_items;
create policy "Users can manage own cart"
  on public.cart_items for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Orders Policies
drop policy if exists "Users and sellers can view orders" on public.orders;
create policy "Users and sellers can view orders"
  on public.orders for select to authenticated
  using (true);

drop policy if exists "Customers can create own orders" on public.orders;
create policy "Customers can create own orders"
  on public.orders for insert to authenticated
  with check (auth.uid() = buyer_id);

drop policy if exists "Authenticated users can update order status" on public.orders;
create policy "Authenticated users can update order status"
  on public.orders for update to authenticated
  using (true);

-- Order Items Policies
drop policy if exists "Order items viewable by authenticated users" on public.order_items;
create policy "Order items viewable by authenticated users"
  on public.order_items for select to authenticated
  using (true);

drop policy if exists "Customers can insert order items" on public.order_items;
create policy "Customers can insert order items"
  on public.order_items for insert to authenticated
  with check (true);

-- ============================================================================
-- 9. SUPABASE STORAGE BUCKET: 'product-images'
-- ============================================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'product-images',
  'product-images',
  true,
  5242880, -- 5MB limit matching Stitch UI
  array['image/jpeg', 'image/png', 'image/webp', 'image/jpg']
)
on conflict (id) do update
  set public = true,
      file_size_limit = 5242880;

drop policy if exists "Public read access for product-images" on storage.objects;
create policy "Public read access for product-images"
  on storage.objects for select
  using (bucket_id = 'product-images');

drop policy if exists "Authenticated users can upload product-images" on storage.objects;
create policy "Authenticated users can upload product-images"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'product-images');

drop policy if exists "Authenticated users can update product-images" on storage.objects;
create policy "Authenticated users can update product-images"
  on storage.objects for update to authenticated
  using (bucket_id = 'product-images');

drop policy if exists "Authenticated users can delete product-images" on storage.objects;
create policy "Authenticated users can delete product-images"
  on storage.objects for delete to authenticated
  using (bucket_id = 'product-images');

-- ============================================================================
-- 10. INITIAL SEED DATA (Categories, Demo Shops & Stitch Products)
-- ============================================================================
insert into public.categories (name, slug, icon_name, sort_order)
values
  ('All', 'all', 'grid_view', 1),
  ('Groceries', 'groceries', 'shopping_basket', 2),
  ('Electronics', 'electronics', 'devices', 3),
  ('Fashion', 'fashion', 'checkroom', 4),
  ('Fresh Produce', 'fresh-produce', 'eco', 5),
  ('Home & Kitchen', 'home-kitchen', 'kitchen', 6)
on conflict (slug) do nothing;

-- Seed default shops so the marketplace looks rich immediately
insert into public.shops (id, name, vendor_code, description, location, status, is_verified, rating)
values
  ('11111111-1111-1111-1111-111111111101', 'TechZone BD', '#VND-8821', 'Authentic gadgets & accessories in Bangladesh', 'Dhaka Center', 'approved', true, 4.9),
  ('11111111-1111-1111-1111-111111111102', 'Rajshahi Fresh', '#VND-4410', 'Direct farm-fresh fruits & organic produce', 'Rajshahi Hub', 'approved', true, 4.8),
  ('11111111-1111-1111-1111-111111111103', 'Deshi Threads', '#VND-5532', 'Handloom cotton & traditional Bangladeshi attire', 'Mirpur, Dhaka', 'approved', true, 4.7),
  ('11111111-1111-1111-1111-111111111104', 'Bazar Direct', '#VND-2209', 'Daily grocery essentials at wholesale prices', 'Tejgaon, Dhaka', 'approved', true, 4.9)
on conflict (vendor_code) do nothing;

-- Seed initial products matching the Stitch Customer Home Screen & Seller Hub
insert into public.products (
  id, shop_id, category_name, shop_name, title, sku, description,
  price, strike_price, stock, unit, image_url, rating, review_count,
  fast_dispatch, cod_allowed, is_featured, is_active
)
values
  (
    '22222222-2222-2222-2222-222222222201',
    '11111111-1111-1111-1111-111111111101',
    'Electronics',
    'TechZone BD',
    'Wireless ANC Earbuds Pro - Matte Emerald',
    'TZ-EB-101',
    'Active Noise Cancellation up to 42dB, 30-hour battery life with USB-C fast charging, and low-latency gaming mode.',
    1850,
    2400,
    34,
    '1 pair',
    'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?auto=format&fit=crop&w=800&q=80',
    4.9,
    128,
    true,
    true,
    true,
    true
  ),
  (
    '22222222-2222-2222-2222-222222222202',
    '11111111-1111-1111-1111-111111111102',
    'Fresh Produce',
    'Rajshahi Fresh',
    'Organic Himsagar Mango (Carbide Free)',
    'RF-MG-202',
    'Handpicked tree-ripened Himsagar mangoes directly from Rajshahi orchards. 100% chemical and formalin free.',
    320,
    400,
    85,
    '2 kg crate',
    'https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=800&q=80',
    4.8,
    94,
    true,
    true,
    true,
    true
  ),
  (
    '22222222-2222-2222-2222-222222222203',
    '11111111-1111-1111-1111-111111111103',
    'Fashion',
    'Deshi Threads',
    'Premium Handloom Cotton Panjabi - Forest Green',
    'DT-PJ-303',
    'Breathable 100% combed Bangladeshi handloom cotton Panjabi with subtle minimalist embroidery on collar and cuffs.',
    1450,
    1800,
    20,
    '1 pc',
    'https://images.unsplash.com/photo-1617137968427-85924c800a22?auto=format&fit=crop&w=800&q=80',
    4.7,
    63,
    true,
    true,
    false,
    true
  ),
  (
    '22222222-2222-2222-2222-222222222204',
    '11111111-1111-1111-1111-111111111104',
    'Groceries',
    'Bazar Direct',
    'Dinajpur Premium Chinigura Aromatic Rice',
    'BD-RC-404',
    'Authentic first-grade Dinajpur Chinigura aromatic polao rice. Naturally aged for rich aroma and fluffy texture.',
    720,
    820,
    120,
    '5 kg bag',
    'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=800&q=80',
    4.9,
    215,
    true,
    true,
    true,
    true
  ),
  (
    '22222222-2222-2222-2222-222222222205',
    '11111111-1111-1111-1111-111111111101',
    'Electronics',
    'TechZone BD',
    'Wireless Mechanical Keyboard RGB - Hot Swappable',
    'TZ-KB-992',
    'Tri-mode wireless (Bluetooth 5.1 / 2.4GHz / USB-C) compact 75% mechanical keyboard with tactile switches and PBT keycaps.',
    3490,
    4200,
    18,
    '1 unit',
    'https://images.unsplash.com/photo-1587829741301-dc798b83add3?auto=format&fit=crop&w=800&q=80',
    4.9,
    76,
    true,
    true,
    false,
    true
  ),
  (
    '22222222-2222-2222-2222-222222222206',
    '11111111-1111-1111-1111-111111111104',
    'Groceries',
    'Bazar Direct',
    'Sundarban Raw Mustard Flower Honey',
    'BD-HN-606',
    '100% pure unheated natural honey collected from mustard fields and Sundarban apiaries. Lab-tested purity.',
    550,
    680,
    45,
    '500g jar',
    'https://images.unsplash.com/photo-1587049352847-4a222e784d38?auto=format&fit=crop&w=800&q=80',
    4.8,
    142,
    true,
    true,
    false,
    true
  )
on conflict (id) do nothing;
