# FurnitureOS V2 acceptance test checklist

> These are test procedures, not claimed results. Run against a non-production Supabase project.

## Two-tenant isolation
- [ ] Register Shop A with Auth user A, unique slug A, and PIN.
- [ ] Register Shop B with Auth user B, unique slug B, and PIN.
- [ ] Add a distinct product to each shop; verify each storefront only shows its own catalogue.
- [ ] As user A, query `shops`, `products`, `orders`, and `order_items`; verify only A's shop/records are returned (public active product catalogue is intentionally public).
- [ ] As user A, attempt update/delete of B's product UUID; verify zero rows changed / RLS denial.
- [ ] As user A, attempt read/update of B's order UUID; verify no row returned / denied.
- [ ] Attempt insert product with B's `shop_id` while authenticated as A; verify RLS denial.
- [ ] Attempt upload to B UUID folder in Storage as A; verify denied.
- [ ] Call `place_order` for slug A with a B product UUID; verify exception and no order inserted.

## Persistence and workflow
- [ ] Refresh storefront and dashboard; products and orders remain.
- [ ] Sign in as owner on another browser/device; records remain cloud-backed.
- [ ] Place order on A storefront; verify it appears in A dashboard only.
- [ ] Attempt checkout with invalid product, inactive product, zero/oversized quantity, or insufficient stock; verify rejection and transaction rollback.
- [ ] Verify order total uses database prices, not client-supplied prices.
- [ ] Verify stock decrements exactly once for each successful order.
- [ ] Upload valid JPEG/PNG/WebP under 5 MB; verify public image URL loads.
- [ ] Attempt unsupported MIME type / oversized file and cross-tenant storage write.
- [ ] Sign out; protected dashboard redirects to login.
- [ ] Enter wrong PIN five times; verify lockout, then wait 15 minutes or reset test row.

## Deployment / SEO
- [ ] Wildcard DNS resolves `shop-slug.furnitureos.in`.
- [ ] HTTPS and SPA fallback work for wildcard subdomains.
- [ ] Search Console domain property verified and sitemap submitted.
- [ ] Inspect rendered HTML with Google URL Inspection; verify shop-specific title, description, canonical, JSON-LD, and product content are server-rendered.
