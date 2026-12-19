# How to Run Ramu (Phase 1)

Step-by-step guide to run the PostgreSQL database (local Docker or Supabase), Spring Boot 3 + MyBatis-Plus API, backend tests, and Flutter client skeletons on **Windows (PowerShell)** and **macOS / Linux (Bash)**.

---

## 1. Prerequisites

- **Java 21** (e.g. Eclipse Temurin JDK 21) — Maven Wrapper (`mvnw` / `mvnw.cmd`) is bundled inside `backend/`, no global Maven install needed.
- **Flutter stable** (`>= 3.29.0`, Dart `>= 3.8.0`).
- **Docker Desktop** (optional, for local PostgreSQL 16 via `docker-compose.yml`).
- **Supabase project** (optional, if running against hosted Supabase instead of local Docker Postgres).

Verify installed tools:
```powershell
java -version
flutter --version
```

---

## 2. Database Setup (Pick Option A or Option B)

### Option A — Local PostgreSQL (Docker Compose)

1. Copy `.env.example` to `.env`:
   ```powershell
   # Windows PowerShell
   Copy-Item .env.example .env

   # macOS / Linux
   cp .env.example .env
   ```
2. Start PostgreSQL 16:
   ```bash
   docker compose up -d
   docker compose ps
   ```
   Defaults match `backend/src/main/resources/application.yml`:
   - `DB_URL=jdbc:postgresql://localhost:5432/ramu`
   - `DB_USERNAME=ramu`
   - `DB_PASSWORD=ramu_dev_pass`

### Option B — Hosted Supabase PostgreSQL

1. Choose the correct JDBC URL for Spring Boot + Flyway:
   - **Recommended — Direct connection or Session Pooler (port `5432`)**:
     ```text
     jdbc:postgresql://aws-0-<region>.pooler.supabase.com:5432/postgres?sslmode=require
     ```
   - **Transaction Pooler (port `6543`)** — you **must** append `&prepareThreshold=0` to prevent PgBouncer prepared-statement collisions:
     ```text
     jdbc:postgresql://aws-0-<region>.pooler.supabase.com:6543/postgres?sslmode=require&prepareThreshold=0
     ```
2. Export database and Supabase Auth JWT environment variables:
   ```powershell
   # Windows PowerShell
   $env:DB_URL="jdbc:postgresql://aws-0-<region>.pooler.supabase.com:5432/postgres?sslmode=require"
   $env:DB_USERNAME="postgres.<project-ref>"
   $env:DB_PASSWORD="<your-db-password>"
   $env:SUPABASE_JWKS_URI="https://<project-ref>.supabase.co/auth/v1/.well-known/jwks.json"
   $env:SUPABASE_JWT_ISSUER="https://<project-ref>.supabase.co/auth/v1"
   ```
   ```bash
   # macOS / Linux
   export DB_URL="jdbc:postgresql://aws-0-<region>.pooler.supabase.com:5432/postgres?sslmode=require"
   export DB_USERNAME="postgres.<project-ref>"
   export DB_PASSWORD="<your-db-password>"
   export SUPABASE_JWKS_URI="https://<project-ref>.supabase.co/auth/v1/.well-known/jwks.json"
   export SUPABASE_JWT_ISSUER="https://<project-ref>.supabase.co/auth/v1"
   ```
   > For local dev or legacy HS256 Supabase projects, leave `SUPABASE_JWKS_URI` blank and set `SUPABASE_JWT_SECRET` (minimum 32 bytes).
3. Start the backend once (Section 3) so Flyway applies `V1`–`V3` migrations automatically.
4. After migrations succeed, run both SQL scripts in the **Supabase SQL Editor**:
   1. `supabase/storage_buckets.sql` (creates `menu-images`, `promo-banners`, `merch-images`)
   2. `supabase/rls_policies.sql` (enables RLS on all 34 `public` tables, blocks direct client writes, enables Realtime on `order_status_events`)

---

## 3. Run the Backend API (`dev` Profile)

```powershell
# Windows PowerShell
cd backend
.\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=dev"
```
```bash
# macOS / Linux
cd backend
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
```

On startup with the `dev` profile:
- Flyway runs `V1__core_outlets_hr_customers.sql`, `V2__menu_inventory_tables.sql`, and `V3__orders_payments_finance_audit.sql`.
- `DevDataSeeder` seeds baseline data idempotently (skips if outlet `JKT-SCBD` already exists):
  - Outlets: `JKT-SCBD` (SCBD Flagship), `JKT-KMG` (Kemang Roastery)
  - Staff accounts: `owner@ramu.cafe`, `manager.scbd@ramu.cafe`, `cashier.scbd@ramu.cafe`, `waiter.scbd@ramu.cafe`, `barista.scbd@ramu.cafe`, `kitchen.scbd@ramu.cafe`
  - Sample customer: `member@ramu.cafe` (`100` initial points)
  - Dev manager/owner override PIN: `123456` (BCrypt-hashed; **never** reuse in production)

### Verify the API
- Health check: `http://localhost:8080/api/v1/health`
- Public outlets: `http://localhost:8080/api/v1/public/outlets`
- Swagger UI: `http://localhost:8080/swagger-ui.html`
- OpenAPI JSON: `http://localhost:8080/v3/api-docs`

```powershell
curl http://localhost:8080/api/v1/health
```

---

## 4. Run Backend Integration Tests

```powershell
# Windows PowerShell
cd backend
.\mvnw.cmd test -B
```
```bash
# macOS / Linux
cd backend
./mvnw test -B
```

`AbstractPostgresIntegrationTest` automatically selects a real PostgreSQL instance in this order:
1. `TEST_DB_URL` env var (with optional `TEST_DB_USERNAME` / `TEST_DB_PASSWORD`)
2. Testcontainers `postgres:16-alpine` (when Docker daemon is running)
3. Embedded native PostgreSQL (`io.zonky.test:embedded-postgres`) when Docker is stopped

Expected result: `BUILD SUCCESS` with all 5 integration test classes passing (`OrderPricingAndCouponIntegrationTest`, `PaymentCaptureIntegrationTest`, `ConcurrentRewardRedemptionIntegrationTest`, `KdsRollupIntegrationTest`, `ManagerPinOverrideIntegrationTest`).

---

## 5. Run & Verify Flutter Clients

Monorepo packages under `clients/`:
- `clients/packages/ramu_core` — shared API client, Supabase init, enums, DTOs, Riverpod providers
- `clients/apps/mobile` — Customer app skeleton
- `clients/apps/pos` — POS / Waiter / KDS app skeleton
- `clients/apps/admin` — Back-Office Web / Desktop skeleton

### Analyze & Test All 4 Packages

```powershell
# Windows PowerShell
$ErrorActionPreference = 'Stop'
foreach ($pkg in @('packages/ramu_core', 'apps/mobile', 'apps/pos', 'apps/admin')) {
  Push-Location "clients\$pkg"
  flutter pub get
  flutter analyze
  flutter test
  Pop-Location
}
```
```bash
# macOS / Linux
set -e
for pkg in packages/ramu_core apps/mobile apps/pos apps/admin; do
  (cd "clients/$pkg" && flutter pub get && flutter analyze && flutter test)
done
```

### Run Individual Apps

Pass `--dart-define` flags for your backend URL and Supabase credentials (Supabase is optional during Phase 1 smoke checks):

```powershell
# Customer Mobile App
cd clients/apps/mobile
flutter run `
  --dart-define=RAMU_API_BASE_URL=http://localhost:8080/api/v1 `
  --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<your-publishable-or-anon-key>
```

> **Android emulator note**: use `http://10.0.2.2:8080/api/v1` instead of `localhost` so the emulator can reach the Spring Boot server on your host machine.

```powershell
# POS / KDS App (Windows desktop or Chrome)
cd clients/apps/pos
flutter run -d windows --dart-define=RAMU_API_BASE_URL=http://localhost:8080/api/v1
# or: flutter run -d chrome --dart-define=RAMU_API_BASE_URL=http://localhost:8080/api/v1

# Back-Office Admin App (Chrome or Windows desktop)
cd clients/apps/admin
flutter run -d chrome --dart-define=RAMU_API_BASE_URL=http://localhost:8080/api/v1
```

> **Note**: In `ramu_core`, the `--dart-define=SUPABASE_ANON_KEY` value is passed to `Supabase.initialize(url: ..., publishableKey: ...)` to match `supabase_flutter 2.18+`. Passing `--dart-define=SUPABASE_URL=...` also enables cached public Supabase Storage thumbnails (`menu-images`, `promo-banners`, `merch-images`) across the Customer Mobile App; when omitted or offline, static icon fallbacks render automatically.

### Table QR & Pickup Status Board (Phase 5)

- **Table QR Dine-In Ordering**: Fetch seeded `qrToken` values from `GET /api/v1/public/outlets/{outletId}/tables`. Tap the QR icon inside the Customer Mobile app AppBar to scan a table QR code with the camera (`mobile_scanner` on Android, iOS, macOS, and HTTPS/localhost Web) or enter/paste the token or QR URL manually (or launch with `--dart-define=TABLE_QR_TOKEN=<qrToken>`). Note: when generating native platform folders, declare `android.permission.CAMERA` in AndroidManifest and `NSCameraUsageDescription` in iOS/macOS `Info.plist`.
- **Public Pickup Status Display Board**: Open the `apps/pos` app and tap **Pickup Board** directly on the login screen (no staff login needed), or launch it from inside the authenticated POS shell header.

---

## 6. Quick Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `ERROR: prepared statement "S_1" already exists` | Using Supabase transaction pooler (`:6543`) with server-side prepared statements | Append `&prepareThreshold=0` to `DB_URL`, or switch to port `5432` (session/direct pooler). |
| `Configure either SUPABASE_JWKS_URI ... or SUPABASE_JWT_SECRET (>=32 chars HS256)` | Missing JWT config or HS256 secret shorter than 32 characters | Run with `dev` profile, or set `SUPABASE_JWKS_URI` / a 32+ char `SUPABASE_JWT_SECRET`. |
| `failed to connect to the docker API` | Docker Desktop daemon not running | Start Docker Desktop for `docker compose up -d`. Backend `.\mvnw.cmd test` still works without Docker via embedded PostgreSQL. |
| `Port 5432 is already in use` | Another local PostgreSQL instance is bound to `5432` | Stop the other Postgres service or map a different host port in `docker-compose.yml` and update `DB_URL`. |
| `Port 8080 was already in use` | Another process is listening on `8080` | Set `SERVER_PORT=8081` (or pass `-Dserver.port=8081`) and update `RAMU_API_BASE_URL`. |
| Flutter app shows `Offline / unreachable` | Backend not running or wrong host on Android emulator | Confirm `GET /api/v1/health` responds; on Android emulator use `http://10.0.2.2:8080/api/v1`. |
| CORS error in Flutter Web (`chrome`) | Browser origin not in `CORS_ALLOWED_ORIGINS` | Add your Flutter Web origin (e.g. `http://localhost:<port>`) to `CORS_ALLOWED_ORIGINS`. |
