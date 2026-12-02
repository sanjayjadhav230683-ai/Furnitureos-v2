# Build manifest

Generated starter project: FurnitureOS V2
Frontend: React 18 + TypeScript + Vite
Backend contract: Supabase Auth + PostgreSQL + RLS + Storage + SQL RPCs

Files:
- src/App.tsx — public landing/storefront, registration, login, owner dashboard
- src/lib/supabase.ts — browser client using publishable/anon key only
- src/lib/tenant.ts — wildcard subdomain slug resolver
- supabase/migrations/001_furnitureos.sql — tables, RLS, checkout RPC, PIN verification, storage policies
- .env.example — required public environment variables
- README.md — setup, architecture, deployment, gaps
- TESTING.md — manual acceptance/security test procedures
- public/robots.txt and public/sitemap.xml — initial placeholders (dynamic sitemap is not yet implemented)

This is a generated source snapshot, not a deployed service. Live Supabase behavior is unverified.
