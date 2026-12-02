# FurnitureOS V2

A responsive multi-shop furniture storefront and shop-owner dashboard built with React, TypeScript, Vite, and Supabase.

## Implemented

- Email/password account registration and sign-in.
- Shop-owner workspace for shop setup, product listing, order viewing, and storefront sharing.
- Public shop pages at `/shop/<slug>`.
- Furniture product cards with category, price, stock, and image URL.
- Shop owners can publish or hide products.
- Customer cart and checkout with name, phone, and delivery address.
- Optional customer accounts on storefronts, with personal order history.
- Shop owners can update order status: pending, confirmed, preparing, shipped, delivered, or cancelled.
- Database checkout validates products and stock, creates order items, and reduces stock atomically.
- Row Level Security on all application tables with owner/customer-scoped policies.
- Offline/manual order handling only. **No online payment gateway or payment collection is included.**

## Technology

- React 18, TypeScript, Vite
- Supabase Auth and PostgreSQL
- Vercel-ready single-page app routing

## Supabase configuration

The connected Supabase project is in the Mumbai region. The database has the core tables `shops`, `products`, `orders`, and `order_items`, plus customer order ownership and RLS policies.

Set these frontend environment variables in the hosting provider:

- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY` (a Supabase publishable key is also accepted)

Use the values from Supabase Project Settings → API. Never expose a Supabase service-role key or secret key in frontend code.

For authentication, configure the local and production site URLs in Supabase Authentication → URL Configuration. Configure email confirmation and a production SMTP sender before public launch.

## Run locally

Requires Node.js 20+.

```bash
npm install
cp .env.example .env.local
npm run dev
```

## Deploy

Import this repository into Vercel.

- Framework preset: Vite
- Build command: `npm run build`
- Output directory: `dist`
- Environment variables: `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`

The included `vercel.json` handles storefront routes. GitHub Actions is configured to run type checking and a production build on pushes and pull requests.

## Platform administrator setup

The admin dashboard is included and protected by the `platform_admins` table and row-level security. No account is made an administrator automatically. After the intended administrator has registered, the project owner must run this SQL in the Supabase SQL Editor, replacing the email with the exact administrator email:

```sql
insert into public.platform_admins (user_id)
select id from auth.users where lower(email)=lower('admin@example.com')
on conflict (user_id) do nothing;
```

Only run this for an account you control. The administrator can then sign in and open the Admin tab. Do not expose a service-role key in the website.

## Not yet complete / launch blockers

- Vercel is not yet connected and a live deployment has not been verified.
- The admin dashboard is implemented; an administrator account still needs to be explicitly assigned using the SQL above.
- The current shop-owner UI selects a single shop per owner account; multi-shop management by one owner still needs to be completed.
- Categories are free-text fields rather than a managed category catalogue.
- Product images are entered as URLs; direct image upload is not implemented.
- Customer order history is available only for orders placed while signed in; guest orders are not linked to a customer account.
- Automated email/SMS/WhatsApp notifications, invoices, tax handling, and shipping integrations are not implemented.
- CI and end-to-end tests must pass against a configured deployment before public production use.

## Security notes

- RLS is enabled on all four application tables.
- Customers can read only their own signed-in orders; shop owners can read and update orders for their own shop.
- Public storefront and guest checkout use narrowly scoped database RPC functions. The checkout function validates input, confirms every product belongs to the requested shop, locks stock rows, and calculates prices from the database.
- The remaining Supabase security warnings concern the two public RPC functions (`storefront` and `place_order`), which must be callable by anonymous customers. Review the linked Supabase Security Advisor findings before a public launch.
