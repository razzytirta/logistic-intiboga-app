# Implementation status

## Completed in this iteration

- Next.js App Router, TypeScript, Tailwind, PWA-ready layout.
- Role-based dashboard shell and centralized permission map.
- PostgreSQL foundation migration covering master data, requests, approval, procurement, receiving, inventory, delivery, repairs, assets, notifications, and audit logs.
- Unique supplier/invoice constraint.
- Non-negative quantity constraints and stock movement idempotency key.
- Indexes for operational filters and audit history.

## Required before production

1. Create Supabase project and add environment variables (`NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`).
2. Apply the migration in a staging project first.
3. Add security-definer helper functions for role/permission checks and write explicit RLS policies per role and branch scope.
4. Implement server actions for request approval, PO posting, receipt posting, stock movement, delivery confirmation, and asset transfer.
5. Add storage buckets with private policies for invoices and photos.
6. Add integration tests for RLS, concurrent receiving, duplicate invoices, stock-minus prevention, and cross-branch access.
7. Run `npm install`, `npm run lint`, and `npm run build` in an environment with npm registry access.

No production database was changed by this work.
