# Ramu — Multi-Outlet Cafe Platform (Phase 1 Foundation)

Unified multi-outlet cafe system powered by **Java 21 + Spring Boot 3.4 + MyBatis-Plus**, **Supabase** (PostgreSQL, Auth, Realtime, Storage), and **Flutter** clients (Customer Mobile, POS/Waiter/KDS, Back-Office).

> Phase 1 establishes the monorepo, PostgreSQL schema (Flyway + RLS + Storage SQL), modular Java backend with transactional business rules, dev seed, real-PostgreSQL integration tests, and minimal connected Flutter skeletons. Full UI screens belong to Phase 2+.
>
> Looking for step-by-step setup instructions? See **[HOW_TO_RUN.md](HOW_TO_RUN.md)**.

---

## Architecture & Decisions

| Concern | Choice | Why |
|---|---|---|
| Backend Build Tool | **Maven** (`backend/mvnw`) | Predictable Spring Boot + MyBatis-Plus XML resource handling, zero Groovy/Gradle daemon overhead. |
| Backend Runtime | **Java 21 + Spring Boot 3.4.5** | Virtual threads enabled (`spring.threads.virtual.enabled=true`). |
| Persistence | **MyBatis-Plus 3.5.10.1** + `mybatis-plus-jsqlparser` | Explicit SQL XML control for `SELECT ... FOR UPDATE`, atomic ticket sequences, and P&L aggregations. |
| Schema Migrations | **Flyway** (`backend/src/main/resources/db/migration/`) | Single source of truth for schema DDL across local Postgres and Supabase Postgres. |
| Auth | **Supabase Auth JWT** (Spring Security OAuth2 Resource Server) | Supports `RS256`/`ES256` JWKS URI in production and `HS256` secret in local dev. |
| Flutter State Management | **Riverpod** (`flutter_riverpod`) | Compile-safe DI, easy provider overrides for tests, zero BuildContext coupling. |
| Local DB | `docker-compose.yml` (`postgres:16-alpine`) | Matches Supabase PostgreSQL 16 semantics locally. |

### Repository Layout

```text
ramu/
├── docker-compose.yml              # Local PostgreSQL 16
├── .env.example                    # Environment variable reference
├── supabase/                       # Supabase setup, storage buckets, RLS & Realtime SQL
│   ├── README.md
│   ├── storage_buckets.sql
│   ├── rls_policies.sql
│   └── seed_notes.md
├── backend/                        # Spring Boot 3 + Java 21 + MyBatis-Plus API
│   ├── pom.xml
│   ├── mvnw / mvnw.cmd
│   └── src/main/
│       ├── java/com/ramu/
│       │   ├── config/             # MyBatis-Plus, UUID/JSONB TypeHandlers, Security/JWT, OpenAPI, DevDataSeeder
│       │   ├── common/             # ApiResponse, PageResponse, ErrorCode, GlobalExceptionHandler, Idempotency, MoneyUtils
│       │   └── modules/            # auth, outlets, menu, orders, payments, kds, loyalty, promos, reservations, inventory, hr, finance, audit
│       └── resources/
│           ├── db/migration/       # V1..V3 Flyway SQL migrations
│           └── mapper/             # Custom MyBatis XML (FOR UPDATE locks, ticket sequence, P&L)
└── clients/
    ├── packages/ramu_core/         # Shared Dart package (Dio, AuthTokenInterceptor, DTOs, enums, Supabase init, Riverpod)
    ├── apps/mobile/                # Customer mobile skeleton
    ├── apps/pos/                   # POS / Waiter / KDS tablet skeleton
    └── apps/admin/                 # Back-Office Web/Desktop skeleton
```

---

## Key Guardrails Implemented

1. **Supabase JDBC Pooler Mode**
   - Direct / Session Pooler (port `5432`): standard JDBC URL (`?sslmode=require`).
   - Transaction Pooler (port `6543`): **MUST** append `&prepareThreshold=0` to avoid prepared-statement collisions.
2. **MyBatis-Plus + PostgreSQL**
   - `PaginationInnerInterceptor(DbType.POSTGRE_SQL)` + `OptimisticLockerInnerInterceptor`.
   - `map-underscore-to-camel-case: true`.
   - Native `UUID` via `PostgresUuidTypeHandler` (`Types.OTHER`) + `id-type: input`.
   - Native `JSONB` via `PostgresJsonbTypeHandler` (`PGobject("jsonb")`).
   - All timestamps `TIMESTAMPTZ` -> `OffsetDateTime`; money `NUMERIC(12,2)` / unit cost `NUMERIC(12,4)` -> `BigDecimal`; inventory qty `NUMERIC(14,3)`.
3. **RLS & Single Write Path**
   - RLS enabled on every `public` table (`supabase/rls_policies.sql`).
   - Zero `INSERT`/`UPDATE`/`DELETE` policies for `anon`/`authenticated`. All business writes go strictly through the Java API.
   - Safe Realtime subscriptions target `public.order_status_events` (non-financial projection only).
4. **Non-Negotiable Business Rules**
   - Server-side `BigDecimal` pricing only; outlet 86 checks & price overrides; price/modifier snapshots.
   - Atomic `@Transactional` payment capture: split payments, loyalty point earning, base + modifier recipe/BOM stock deduction (negative stock allowed during rush hour + low-stock alerts), `finance_ledger` posting, KDS `queued` transition, Realtime status event, and idempotency replay.
   - `SELECT ... FOR UPDATE` with deterministic lock ordering (`customer -> reward`, sorted `inventory_item_id`).
   - KDS item-to-order roll-up (`queued -> preparing -> ready -> served`).
   - BCrypt-hashed manager/owner override PINs writing JSONB entries to `audit_logs` (raw PIN never stored/logged).

---

## Quick Start Commands

### 1. Local PostgreSQL (or Supabase)
```bash
cp .env.example .env
docker compose up -d
```
For Supabase instead of local Postgres, see [supabase/README.md](supabase/README.md).

### 2. Run Backend API (with Dev Seed)
```bash
cd backend
# Windows PowerShell
.\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=dev"
# macOS / Linux
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
```
- Health Check: `http://localhost:8080/api/v1/health`
- Swagger UI: `http://localhost:8080/swagger-ui.html`
- Dev Manager Override PIN: `123456` (see [supabase/seed_notes.md](supabase/seed_notes.md))

### 3. Run Backend Integration Tests
Integration tests automatically pick: (1) `TEST_DB_URL` if set, (2) Testcontainers `postgres:16-alpine` if Docker daemon is running, or (3) embedded native PostgreSQL (`io.zonky.test:embedded-postgres`).
```bash
cd backend
.\mvnw.cmd test    # Windows
./mvnw test        # macOS / Linux
```

### 4. Flutter Clients
```bash
# Shared package
cd clients/packages/ramu_core && flutter pub get && flutter analyze && flutter test

# Apps (pass --dart-define values for Supabase & API URL)
cd clients/apps/mobile && flutter pub get && flutter analyze && flutter test
cd clients/apps/pos    && flutter pub get && flutter analyze && flutter test
cd clients/apps/admin  && flutter pub get && flutter analyze && flutter test

# Example run pointing at local backend
flutter run \
  --dart-define=RAMU_API_BASE_URL=http://localhost:8080/api/v1 \
  --dart-define=SUPABASE_URL=https://<ref>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

---

## Recommended Phase 2 Next Step
Implement **vertical slice #1 end-to-end across POS + KDS**:
1. Supabase Auth login screen + `GET /api/v1/me` role routing in `ramu_core`.
2. POS tablet order builder (outlet menu, modifiers, coupon code, dine-in table selector) + split payment capture modal + cash drawer open/close.
3. KDS live queue subscribed to `public.order_status_events` via Supabase Realtime with one-tap `queued -> preparing -> ready -> served` buttons.
