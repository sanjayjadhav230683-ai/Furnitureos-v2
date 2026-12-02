# FurnitureOS V2

Multi-tenant furniture commerce starter built with React + TypeScript + Vite and Supabase PostgreSQL/Auth/Storage.

## V1 inspection

No V1 source file was attached to this conversation or found in the available file library, so this implementation starts from a clean codebase. Supply the V1 project later to port its exact branding and workflows.

## Architecture and security

- One shared Postgres database; `shops.owner_id` binds a shop to `auth.uid()`.
- RLS is enabled on every tenant table. Owner reads/writes are constrained through the authenticated user's shop ownership.
- Anonymous clients have no direct table read grant for shops or products. Public storefront data is exposed only through `get_public_shop(slug)` and `get_shop_catalog(slug)` security-definer RPCs, which scope results to one slug.
- Checkout calls `place_order`, a transaction that resolves the shop by slug, validates every product belongs to that shop, reads prices from Postgres, checks stock, decrements stock, and inserts order + line items atomically.
- Owner login requires Supabase Auth email/password **and** a six-digit PIN. PIN hashes use bcrypt (`crypt`/`gen_salt`), with a five-failure/15-minute lock.
- No service-role key is used in the browser.
- Shop images are publicly readable but writes/deletes are restricted to the owner's shop UUID folder.
- Password recovery/email confirmation should be configured in Supabase Auth before production.

## Local setup

1. Create a Supabase project at https://supabase.com/dashboard.
2. In SQL Editor, run `supabase/migrations/001_furnitureos.sql`.
3. In Project Settings → API, copy the Project URL and publishable/anon key. Put them in `.env.local` based on `.env.example`.
4. In Authentication → URL Configuration, add local URL `http://localhost:5173` and production URLs. Configure email confirmation and SMTP for production.
5. Install Node.js 20+ then:
   ```bash
   npm install
   npm run dev
   ```
6. Open `http://localhost:5173`, register a shop, and sign in.

## Domain / tenant routing

Configure wildcard DNS `*.furnitureos.in` to your hosting provider and add the wildcard domain `*.furnitureos.in` in Vercel/Cloudflare Pages. The app resolves the first hostname label as the shop slug. For local tenant preview use `http://localhost:5173/?shop=your-slug`. A production apex domain can host the platform landing page.

## Deploy (Vercel)

- Import the Git repository into Vercel.
- Framework: Vite; build `npm run build`; output `dist`.
- Add `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, `VITE_PLATFORM_DOMAIN`, and `VITE_PUBLIC_BASE_URL`.
- Add wildcard domain `*.furnitureos.in` and configure DNS per Vercel.
- Add SPA rewrite to `/index.html` (Vercel generally handles Vite SPA fallback; otherwise add `vercel.json`).
- For Cloudflare Pages, use `npm run build`, output `dist`, add wildcard custom domain and SPA fallback.

## Required accounts / credentials

- Supabase project (database, Auth, Storage); only URL + publishable/anon key go into frontend env.
- Domain registrar/DNS access for `furnitureos.in` and wildcard DNS.
- Vercel or Cloudflare account for hosting.
- Production SMTP provider / verified sender for reliable confirmation and recovery email.
- Google Search Console account to verify the domain.
- Optional: WhatsApp Business number; payment gateway credentials are not included because checkout currently records cash/manual orders only.

Never put Supabase `service_role` or database password in Vite environment variables.

## SEO / Google

Current implementation emits a shared base title/description. Per-shop metadata and schema.org Product/LocalBusiness JSON-LD should be added via SSR/prerender (e.g. Next.js) before treating this as SEO-complete. This Vite SPA storefront can be crawled inconsistently and does not yet generate a sitemap or robots.txt. Add domain verification in Search Console, submit a generated sitemap, ensure each shop has unique descriptions, contact/location data, canonical URL, and crawlable server-rendered product pages. Indexing/ranking are controlled by Google and are not guaranteed.

## Known gaps before production

- Registration requires email confirmation configuration. Supabase default confirmation settings may leave the session unauthenticated until the owner confirms email; user should then sign in before dashboard access.
- Add product image uploads currently use Supabase Storage. Shop logo setting is currently a URL field (not upload UI).
- Storefront cart is in-memory only; orders persist after the checkout transaction.
- Customer order-history account/OTP is not implemented.
- Rate limiting is per shop PIN lockout in SQL, but broader IP-level signup/checkout abuse protection requires an edge/WAF layer.
- No payment gateway, tax/invoice workflow, shipping integrations, or automated email/WhatsApp notifications.
- Dashboard settings update, product/order operations rely on RLS and RPC constraints; add audit logs and operational monitoring for production.
- PIN is a second factor after password, not a replacement for account authentication.

## Testing status

No Supabase credentials or live project were provided, so database migrations, RLS, storage, registration, checkout, cross-tenant attacks, persistence across devices, and deployment have **not** been executed against a live service. `npm run build` / typecheck status should be verified locally after dependency installation. Follow `TESTING.md`.

## Security test checklist

See `TESTING.md`. Test with two independent Auth users and two shops, and attempt direct PostgREST reads/updates with each user's JWT. Verify public active product read, hidden product denial, tenant isolation, stock validation, SQL transaction rollback, PIN lockout, and storage path restrictions.
