# FurnitureOS V2

A multi-shop furniture storefront and shop-owner dashboard built with React, TypeScript, Vite, and Supabase.

## Included in this build

- Email/password account registration and sign-in for shop owners.
- One shop per owner account, with a public storefront at `/shop/<slug>`.
- Furniture product listing with category, price, stock, and image URL.
- Customer cart and checkout form (name, phone, delivery address).
- Shop-owner product and order views.
- PostgreSQL order creation that reads prices from the database, validates stock, and decrements stock transactionally.
- Row Level Security on all application tables and owner-scoped access.
- Offline/manual order handling only. **No payment gateway or online payment collection is included.**

## Tech stack

- React 18 + TypeScript + Vite
- Supabase Auth + PostgreSQL
- Vercel-ready SPA routing

## Supabase setup

1. Create a Supabase project.
2. Apply the SQL migrations in `supabase/migrations` in numerical order. The live project used during development is in the Mumbai region.
3. Copy the Project URL and the publishable key (or legacy anon key) from Supabase Project Settings → API.
4. Set these frontend environment variables in the hosting provider:

   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`

5. In Supabase Authentication → URL Configuration, add the local and production site URLs. Configure email confirmation and a production SMTP sender before public launch.

Never put a Supabase service-role or secret key in frontend environment variables.

## Run locally

Requires Node.js 20+.

```bash
npm install
cp .env.example .env.local
npm run dev
```

Open the local Vite URL shown in the terminal.

## Deploy

Import this repository into Vercel. Use:
- Framework preset: Vite
- Build command: `npm run build`
- Output directory: `dist`
- Environment variables: `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`

The included `vercel.json` routes storefront URLs back to the SPA.

## Current limitations — not yet production complete

- Hosting has not yet been connected and a live deployment has not been verified.
- There is no platform-admin dashboard or admin role assignment yet.
- Customers can place guest orders; separate customer accounts and order history are not implemented.
- Each owner account can create one shop. Multiple shops are supported across different owner accounts.
- Categories are currently free-text product fields, not a separately managed category catalogue.
- Product images use an image URL; direct file upload is not implemented.
- No payment gateway, tax/invoice, shipping integration, or automated SMS/WhatsApp/email order notifications.
- Build and end-to-end tests must pass in CI and against a configured deployment before production use.

## Security notes

- RLS is enabled on `shops`, `products`, `orders`, and `order_items`.
- Direct anonymous table access is revoked. Public storefront and checkout use narrowly scoped database RPC functions.
- Public checkout RPCs are SECURITY DEFINER by design because anonymous customers do not have direct table write permissions. They validate shop, product ownership, quantity, and stock, and use a fixed search path.
- Shop creation is SECURITY INVOKER and requires an authenticated user with an owner-matching insert policy.
- Review Supabase Security Advisor findings before production. The remaining SECURITY DEFINER warnings relate to the public storefront and guest checkout RPCs, which are intentionally callable by customers.
