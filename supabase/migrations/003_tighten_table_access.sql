drop policy if exists "shop owner insert" on public.shops;
create policy "shop owner insert" on public.shops for insert to authenticated with check (owner_id = (select auth.uid()));

create or replace function public.create_shop(p_name text,p_slug text,p_city text)
returns uuid language plpgsql security invoker set search_path=public,pg_temp as $$
declare sid uuid;
begin
  if auth.uid() is null then raise exception 'Please sign in'; end if;
  if length(trim(coalesce(p_name,''))) not between 2 and 100 then raise exception 'Shop name must be 2 to 100 characters'; end if;
  if length(trim(coalesce(p_city,''))) not between 2 and 100 then raise exception 'City must be 2 to 100 characters'; end if;
  if trim(coalesce(p_slug,'')) !~ '^[A-Za-z0-9][A-Za-z0-9-]{1,48}[A-Za-z0-9]$' then raise exception 'Use a 3 to 50 character shop URL with letters, numbers, and hyphens'; end if;
  insert into public.shops(owner_id,name,slug,city) values(auth.uid(),trim(p_name),lower(trim(p_slug)),trim(p_city)) returning id into sid;
  return sid;
end; $$;

revoke all on public.shops,public.products,public.orders,public.order_items from anon;
revoke all on public.shops,public.products,public.orders,public.order_items from authenticated;
grant select,insert,update on public.shops to authenticated;
grant select,insert,update,delete on public.products to authenticated;
grant select,update on public.orders to authenticated;
grant select on public.order_items to authenticated;
revoke all on function public.create_shop(text,text,text) from public,anon,authenticated;
grant execute on function public.create_shop(text,text,text) to authenticated;
