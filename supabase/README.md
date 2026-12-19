# Supabase Setup Guide — Ramu Platform

Flyway inside `backend/src/main/resources/db/migration/` is the **single source of truth** for schema DDL.
Apply those same migrations to Supabase PostgreSQL via Spring Boot startup (or Flyway CLI), then run the Supabase-specific SQL scripts in this folder.

## 1. Database Connection Mode (Important)

- **Recommended for Spring Boot + Flyway**: Supabase **Direct Connection** or **Session Pooler (port 5432)**.
  ```
  DB_URL=jdbc:postgresql://aws-0-<region>.pooler.supabase.com:5432/postgres?sslmode=require
  ```
- **If using Transaction Pooler (port 6543)**: You **must** append `prepareThreshold=0` to prevent PgBouncer prepared-statement collisions:
  ```
  DB_URL=jdbc:postgresql://aws-0-<region>.pooler.supabase.com:6543/postgres?sslmode=require&prepareThreshold=0
  ```

## 2. Applying Schema Migrations

Run the Java API once pointed at your Supabase Postgres URL (with `SPRING_PROFILES_ACTIVE=prod` or `dev`):

```bash
export DB_URL="jdbc:postgresql://<host>:5432/postgres?sslmode=require"
export DB_USERNAME="postgres.<project-ref>"
export DB_PASSWORD="<db-password>"
cd backend && ./mvnw spring-boot:run
```

Flyway runs `V1__core_outlets_hr_customers.sql`, `V2__menu_inventory_tables.sql`, and `V3__orders_payments_finance_audit.sql` automatically.

## 3. Supabase Security, Storage & Realtime Scripts

After Flyway migrations succeed, run these scripts in the **Supabase SQL Editor** (or via `psql`):

1. `supabase/storage_buckets.sql` — Creates `menu-images`, `promo-banners`, and `merch-images` buckets (public read, `service_role` write only).
2. `supabase/rls_policies.sql` — Enables Row Level Security on every `public` table, blocks all direct client writes, grants scoped read-only access for catalog browsing and `order_status_events` Realtime subscriptions, and registers `order_status_events` in the `supabase_realtime` publication.

> **Write Path Guardrail**: Never call `.insert()`, `.update()`, or `.delete()` directly on business tables from Flutter. All writes go through the Java Spring Boot API so server-side pricing, `SELECT ... FOR UPDATE` locking, idempotency, inventory deduction, finance ledger entries, and audit logging are guaranteed.

## 4. JWT Authentication

- Production: set `SUPABASE_JWKS_URI=https://<project-ref>.supabase.co/auth/v1/.well-known/jwks.json` and `SUPABASE_JWT_ISSUER=https://<project-ref>.supabase.co/auth/v1`.
- Legacy HS256 / local dev: set `SUPABASE_JWT_SECRET` (leave `SUPABASE_JWKS_URI` blank).
- Link Supabase Auth users (`auth.users.id`) to `public.staff.auth_user_id` or `public.customers.auth_user_id`. Calling `GET /api/v1/me` auto-provisions a `customers` row for authenticated users who are not yet in `staff` or `customers`.
