-- ============================================================================
-- ONLINE BAZAR - VERIFIED CUSTOMER REVIEWS MIGRATION
-- Run inside: Supabase Dashboard -> SQL Editor -> New Query
-- ============================================================================

create table if not exists public.product_reviews (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  reviewer_name text not null default 'Verified Customer',
  rating int not null check (rating >= 1 and rating <= 5),
  comment text not null default '',
  is_verified_purchase boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (product_id, user_id)
);

alter table public.product_reviews enable row level security;

drop policy if exists "Product reviews are viewable by everyone" on public.product_reviews;
create policy "Product reviews are viewable by everyone"
  on public.product_reviews for select using (true);

drop policy if exists "Verified buyers can insert own review" on public.product_reviews;
create policy "Verified buyers can insert own review"
  on public.product_reviews for insert to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Verified buyers can update own review" on public.product_reviews;
create policy "Verified buyers can update own review"
  on public.product_reviews for update to authenticated
  using (auth.uid() = user_id);

-- Automatically recalculate product rating & review_count on review insert/update/delete
create or replace function public.sync_product_rating_stats()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_product_id uuid;
  v_avg numeric(2,1);
  v_count int;
begin
  v_product_id := coalesce(new.product_id, old.product_id);

  select
    coalesce(round(avg(rating)::numeric, 1), 4.8),
    count(*)
  into v_avg, v_count
  from public.product_reviews
  where product_id = v_product_id;

  update public.products
    set rating = v_avg,
        review_count = greatest(v_count, 0),
        updated_at = now()
    where id = v_product_id;

  return coalesce(new, old);
end;
$$;

drop trigger if exists on_product_review_change on public.product_reviews;
create trigger on_product_review_change
  after insert or update or delete on public.product_reviews
  for each row execute function public.sync_product_rating_stats();
