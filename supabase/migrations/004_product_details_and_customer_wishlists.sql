alter table public.products add column if not exists dimensions text;
alter table public.products add column if not exists material text;

create table if not exists public.wishlists (
  user_id uuid not null references auth.users(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, product_id)
);
alter table public.wishlists enable row level security;
grant select, insert, delete on public.wishlists to authenticated;

drop policy if exists "customers read own wishlist" on public.wishlists;
create policy "customers read own wishlist" on public.wishlists
for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "customers add active products to own wishlist" on public.wishlists;
create policy "customers add active products to own wishlist" on public.wishlists
for insert to authenticated with check (
  (select auth.uid()) = user_id
  and exists (select 1 from public.products p where p.id = product_id and p.active = true)
);

drop policy if exists "customers remove own wishlist items" on public.wishlists;
create policy "customers remove own wishlist items" on public.wishlists
for delete to authenticated using ((select auth.uid()) = user_id);

create index if not exists wishlists_product_id_idx on public.wishlists(product_id);