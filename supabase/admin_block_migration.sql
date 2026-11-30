-- ============================================================================
-- ONLINE BAZAR - ADMIN BLOCKING & POLICY VIOLATION MIGRATION
-- Run this script inside: Supabase Dashboard -> SQL Editor -> New Query
-- Safe & Idempotent: Will NOT delete or break any existing data!
-- ============================================================================

-- 1. Add blocking fields to profiles (safe for existing users)
alter table public.profiles
  add column if not exists is_blocked boolean not null default false;

alter table public.profiles
  add column if not exists block_reason text not null default '';

alter table public.profiles
  add column if not exists blocked_at timestamptz;

-- 2. Platform Policies Table (Seller & Customer Rules)
create table if not exists public.platform_policies (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  target_role text not null check (target_role in ('seller', 'customer', 'both')),
  title text not null,
  description text not null,
  severity text not null default 'high' check (severity in ('warning', 'high', 'critical')),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.platform_policies enable row level security;

drop policy if exists "Platform policies are viewable by everyone" on public.platform_policies;
create policy "Platform policies are viewable by everyone"
  on public.platform_policies for select using (true);

-- Seed standard Seller & Customer marketplace policies
insert into public.platform_policies (code, target_role, title, description, severity)
values
  (
    'SEL-01',
    'seller',
    'Fake or Counterfeit Products',
    'Selling counterfeit, expired, damaged, or illegal products is strictly prohibited.',
    'critical'
  ),
  (
    'SEL-02',
    'seller',
    'Misleading Product Listing',
    'Product photos, prices, weights, and descriptions must accurately match the delivered item.',
    'high'
  ),
  (
    'SEL-03',
    'seller',
    'Repeated Order Cancellation / Non-Delivery',
    'Repeatedly failing to ship confirmed orders or delaying dispatch without valid cause.',
    'high'
  ),
  (
    'CUS-01',
    'customer',
    'Fake COD Orders / Refusal at Doorstep',
    'Placing fake Cash-on-Delivery orders or repeatedly refusing parcels after dispatch.',
    'high'
  ),
  (
    'CUS-02',
    'customer',
    'Spamming or Fraudulent Activity',
    'Creating fake reviews, abusing vouchers, or attempting payment fraud.',
    'critical'
  ),
  (
    'GEN-01',
    'both',
    'Abusive Behavior or Harassment',
    'Harassing, threatening, or using abusive language toward customers, sellers, or riders.',
    'critical'
  )
on conflict (code) do nothing;

-- 3. Trigger: Automatically suspend/restore seller shop & products when seller is blocked/unblocked
create or replace function public.sync_seller_block_state()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.is_blocked is distinct from old.is_blocked then
    if new.is_blocked = true then
      new.blocked_at := coalesce(new.blocked_at, now());
      if new.role = 'seller' then
        update public.shops
          set status = 'suspended'
          where owner_id = new.id;
        update public.products
          set is_active = false,
              updated_at = now()
          where seller_id = new.id;
      end if;
    else
      new.blocked_at := null;
      new.block_reason := '';
      if new.role = 'seller' then
        update public.shops
          set status = 'approved'
          where owner_id = new.id;
        update public.products
          set is_active = (stock > 0),
              updated_at = now()
          where seller_id = new.id;
      end if;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists on_profile_block_change on public.profiles;
create trigger on_profile_block_change
  before update on public.profiles
  for each row execute function public.sync_seller_block_state();

-- 4. Helper function to check if current user is NOT blocked (enforced in RLS)
create or replace function public.is_user_active(uid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select not coalesce(
    (select p.is_blocked from public.profiles p where p.id = uid),
    false
  );
$$;

-- Tighten write policies so blocked sellers/customers cannot place orders or list products
drop policy if exists "Authenticated users can insert products" on public.products;
create policy "Authenticated users can insert products"
  on public.products for insert to authenticated
  with check ((auth.uid() = seller_id or seller_id is null) and public.is_user_active(auth.uid()));

drop policy if exists "Sellers can update own products" on public.products;
create policy "Sellers can update own products"
  on public.products for update to authenticated
  using (auth.uid() = seller_id and public.is_user_active(auth.uid()));

drop policy if exists "Customers can create own orders" on public.orders;
create policy "Customers can create own orders"
  on public.orders for insert to authenticated
  with check (auth.uid() = buyer_id and public.is_user_active(auth.uid()));
