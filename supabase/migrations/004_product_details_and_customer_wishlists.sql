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

-- Include the new product specifications in public shop product payloads.
create or replace function public.storefront(p_slug text)
returns jsonb
language sql
stable
security definer
set search_path to 'public', 'pg_temp'
as $function$
  select jsonb_build_object(
    'shop', jsonb_build_object('id',s.id,'name',s.name,'slug',s.slug,'city',s.city),
    'products', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',p.id,'name',p.name,'description',p.description,'price',p.price,
        'stock',p.stock,'category',p.category,'image_url',p.image_url,
        'dimensions',p.dimensions,'material',p.material
      ) order by p.created_at desc)
      from public.products p where p.shop_id=s.id and p.active=true and p.stock>0
    ),'[]'::jsonb)
  )
  from public.shops s where s.slug=lower(trim(p_slug));
$function$;
