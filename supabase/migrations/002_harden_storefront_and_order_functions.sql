create or replace function public.create_shop(p_name text, p_slug text, p_city text)
returns uuid language plpgsql security definer set search_path = public, pg_temp as $$
declare sid uuid;
begin
  if auth.uid() is null then raise exception 'Please sign in'; end if;
  if length(trim(coalesce(p_name,''))) not between 2 and 100 then raise exception 'Shop name must be 2 to 100 characters'; end if;
  if length(trim(coalesce(p_city,''))) not between 2 and 100 then raise exception 'City must be 2 to 100 characters'; end if;
  if trim(coalesce(p_slug,'')) !~ '^[A-Za-z0-9][A-Za-z0-9-]{1,48}[A-Za-z0-9]$' then raise exception 'Use a 3 to 50 character shop URL with letters, numbers, and hyphens'; end if;
  insert into public.shops(owner_id,name,slug,city) values(auth.uid(),trim(p_name),lower(trim(p_slug)),trim(p_city)) returning id into sid;
  return sid;
end; $$;

create or replace function public.storefront(p_slug text)
returns jsonb language sql stable security definer set search_path = public, pg_temp as $$
  select jsonb_build_object(
    'shop', jsonb_build_object('id',s.id,'name',s.name,'slug',s.slug,'city',s.city),
    'products', coalesce((select jsonb_agg(jsonb_build_object(
      'id',p.id,'name',p.name,'description',p.description,'price',p.price,
      'stock',p.stock,'category',p.category,'image_url',p.image_url
    ) order by p.created_at desc) from public.products p
      where p.shop_id=s.id and p.active=true and p.stock>0),'[]'::jsonb)
  ) from public.shops s where s.slug=lower(trim(p_slug));
$$;

create or replace function public.place_order(p_slug text,p_name text,p_phone text,p_address text,p_items jsonb)
returns uuid language plpgsql security definer set search_path = public, pg_temp as $$
declare s public.shops%rowtype; it jsonb; pr public.products%rowtype; q int; oid uuid; total numeric:=0; item_count int;
begin
  if length(trim(coalesce(p_name,''))) not between 2 and 100 then raise exception 'Enter your name'; end if;
  if length(trim(coalesce(p_phone,''))) not between 7 and 20 then raise exception 'Enter a valid phone number'; end if;
  if length(trim(coalesce(p_address,''))) not between 8 and 500 then raise exception 'Enter your delivery address'; end if;
  select * into s from public.shops where slug=lower(trim(p_slug));
  if not found then raise exception 'Shop not found'; end if;
  if jsonb_typeof(p_items)<>'array' then raise exception 'Invalid cart'; end if;
  item_count:=jsonb_array_length(p_items);
  if item_count<1 or item_count>30 then raise exception 'Cart must contain 1 to 30 items'; end if;
  if exists(select 1 from jsonb_array_elements(p_items) x group by x->>'product_id' having count(*)>1) then raise exception 'Cart contains duplicate products'; end if;
  for it in select * from jsonb_array_elements(p_items) loop
    if coalesce(it->>'product_id','') !~* '^[0-9a-f-]{36}$' then raise exception 'Invalid product'; end if;
    if coalesce(it->>'quantity','') !~ '^[0-9]{1,3}$' then raise exception 'Invalid quantity'; end if;
    q:=(it->>'quantity')::int;
    if q<1 or q>50 then raise exception 'Quantity must be between 1 and 50'; end if;
    select * into pr from public.products where id=(it->>'product_id')::uuid and shop_id=s.id and active=true for update;
    if not found or pr.stock<q then raise exception 'Product unavailable or insufficient stock'; end if;
    total:=total+pr.price*q;
  end loop;
  insert into public.orders(shop_id,customer_name,phone,address,total) values(s.id,trim(p_name),trim(p_phone),trim(p_address),total) returning id into oid;
  for it in select * from jsonb_array_elements(p_items) loop
    q:=(it->>'quantity')::int;
    select * into pr from public.products where id=(it->>'product_id')::uuid and shop_id=s.id;
    insert into public.order_items(order_id,product_id,product_name,quantity,unit_price) values(oid,pr.id,pr.name,q,pr.price);
    update public.products set stock=stock-q where id=pr.id;
  end loop;
  return oid;
end; $$;

revoke all on function public.create_shop(text,text,text) from public,anon,authenticated;
revoke all on function public.storefront(text) from public,anon,authenticated;
revoke all on function public.place_order(text,text,text,text,jsonb) from public,anon,authenticated;
grant execute on function public.create_shop(text,text,text) to authenticated;
grant execute on function public.storefront(text) to anon,authenticated;
grant execute on function public.place_order(text,text,text,text,jsonb) to anon,authenticated;
