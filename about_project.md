# Ramu — About Project & Roadmap

Ramu is a unified **multi-outlet cafe management and ordering platform** built with Java 21 + Spring Boot 3 + MyBatis-Plus, Supabase (PostgreSQL, Auth, Realtime, Storage), and Flutter clients (Customer Mobile, POS/Waiter/KDS, Management Back-Office).

> Note: Ramu is a cafe operations and money-management platform (POS sales tracking, cash drawer reconciliation, income/expense finance ledger, P&L). It does not process direct bank settlements or act as a banking application.

---

## Completed Features

### Phase 1 — Platform Foundation

1. **Monorepo & Local Dev Infrastructure**
   - `docker-compose.yml` running `postgres:16-alpine` for local development.
   - `.env.example` documenting DB pooler modes (port `5432` direct/session vs port `6543` transaction pooler with `prepareThreshold=0`), Supabase Auth/JWT variables, CORS origins, and Flutter `--dart-define` API base URL.
   - `supabase/storage_buckets.sql` creating `menu-images`, `promo-banners`, and `merch-images` buckets (public read, `service_role` write).
   - `supabase/rls_policies.sql` enabling RLS on all 34 `public` tables, blocking direct client writes, exposing read-only catalog access, scoping `order_status_events` via `private.is_staff_for_outlet(uuid)` with cached `(SELECT auth.uid())`, and registering `order_status_events` in `supabase_realtime`.
   - `supabase/seed_notes.md` & `supabase/README.md` guiding Flyway application and Supabase Auth linkage.
   - `HOW_TO_RUN.md` providing step-by-step Windows PowerShell & macOS/Linux run, test, Supabase pooler, and troubleshooting instructions.

2. **PostgreSQL Schema Migrations (Flyway V1–V3)**
   - **V1**: `outlets`, `staff`, `staff_shifts`, `customers` (`points_balance >= 0`), `loyalty_ledger` (immutable), `rewards`, `customer_coupons`, `promos`.
   - **V2**: `menu_categories` (mapped to `bar`/`kitchen`/`retail` prep stations), `menu_items`, `modifier_options`, `menu_item_modifier_links`, `outlet_menu_availability` (86 toggle & price override), `inventory_items`, `outlet_inventory` (negative stock permitted for rush-hour continuity), `recipe_items` (base item or modifier XOR constraint), `inventory_movements` (immutable), `suppliers`, `purchase_orders` (+ items), `stock_transfers` (+ items), `dining_tables` (with `qr_token` for future table QR ordering), `reservations`.
   - **V3**: `outlet_ticket_sequences`, `cash_sessions`, `orders` (`channel`: `mobile_app`/`pos`/`table_qr`; `fulfillment_type`: `dine_in`/`pickup`), `order_items`, `order_item_modifiers`, `payments` (multi-method split payments), `idempotency_records`, `finance_ledger`, `audit_logs` (`JSONB` payload), `order_status_events` (non-financial Realtime projection).

3. **Java 21 + Spring Boot 3.4.5 + MyBatis-Plus Backend**
   - Virtual threads enabled, Springdoc OpenAPI/Swagger UI at `/swagger-ui.html`.
   - Custom `PostgresUuidTypeHandler` (`Types.OTHER`), `PostgresJsonbTypeHandler` (`PGobject("jsonb")`), `PaginationInnerInterceptor(DbType.POSTGRE_SQL)`, `OptimisticLockerInnerInterceptor`, `map-underscore-to-camel-case: true`.
   - Stateless Spring Security OAuth2 Resource Server supporting `RS256`/`ES256` JWKS URI and `HS256` secret fallback, resolving Supabase `sub` to `staff` or `customers` roles.
   - Standardized `ApiResponse<T>`, `PageResponse<T>`, `ErrorCode`, `GlobalExceptionHandler`, `IdempotencyService`, and `MoneyUtils` (`BigDecimal` `HALF_UP`).
   - 13 modular domain packages (`auth`, `outlets`, `menu`, `orders`, `payments`, `kds`, `loyalty`, `promos`, `reservations`, `inventory`, `hr`, `finance`, `audit`) exposing `/api/v1` REST APIs with role guards.
   - Atomic business rules:
     - Strictly server-side `BigDecimal` pricing, modifier link validation, outlet 86 check, price overrides, and coupon `SELECT ... FOR UPDATE` validation.
     - Atomic daily outlet ticket sequence upsert (`ON CONFLICT ... DO UPDATE ... RETURNING`).
     - `@Transactional` payment capture: split payments, loyalty points earn, base + modifier recipe BOM auto-deduction (sorted lock order, negative stock allowed + low-stock alerts), `finance_ledger` posting, KDS `queued` transition, `order_status_events` emission, and idempotency replay.
     - Concurrent-safe reward redemption (`customer -> reward` `FOR UPDATE` locking).
     - KDS item-to-order roll-up (`queued -> preparing -> ready -> served`).
     - BCrypt-hashed manager/owner override PIN verification with immutable `audit_logs` (raw PIN never stored/logged).
   - Idempotent `DevDataSeeder` (`@Profile("dev")`) seeding 2 outlets, 6 staff across all roles, tables, menu, modifiers, base & modifier recipes, inventory, rewards, promos, and a sample customer.

4. **Flutter Multi-Package Skeletons**
   - `clients/packages/ramu_core`: Riverpod + Dio client + `AuthTokenInterceptor` + shared enums/DTOs + conditional `RamuSupabase.initializeIfConfigured` + strict lint rules.
   - `clients/apps/mobile`, `clients/apps/pos`, `clients/apps/admin`: Minimal smoke screens linked to `ramu_core` verifying API health check & mode switching.

---

## Todo List (Next Phases)

- [ ] **Phase 2A — Auth & Role Routing**: Build Supabase Auth login/signup flows and `GET /api/v1/me` role-based shell routing across Mobile, POS, and Admin apps.
- [ ] **Phase 2B — POS & Cash Drawer UI**: Build tablet order entry (categories, modifiers, table selection, coupons), split payment capture modal, open/close cash drawer reconciliation, waste logging, and manager PIN override dialog.
- [ ] **Phase 2C — KDS Realtime Display**: Subscribe POS/KDS view to `public.order_status_events` via Supabase Realtime with station filtering (`bar`, `kitchen`, `retail`), bump buttons, and audio alerts.
- [ ] **Phase 3 — Customer Mobile App UI**: Outlet selector, menu browser with modifiers, dine-in/pickup checkout, loyalty points & rewards redemption, coupon wallet, promos feed, and table reservations.
- [ ] **Phase 4 — Back-Office Management UI**: Multi-outlet inventory dashboard with low-stock badges, recipe/BOM editor, PO & inter-outlet transfer workflows, 86/price override matrix, HR staff/shift scheduling & clock-in/out, promos/rewards CRUD, finance ledger + P&L charts, and audit log viewer.
- [ ] **Phase 5 — Future Hooks**: Table QR dine-in ordering flow (`channel = table_qr`) and lightweight public pickup status display board.
- [ ] **Localization (EN / ID)**: Add `flutter_localizations` + ARB files (English & Bahasa Indonesia) to `ramu_core` and all Flutter apps so zero user-facing copy is hardcoded in Dart files.
- [ ] **Supabase Storage Upload Endpoint**: Add signed upload URL / multipart upload service for `menu-images`, `promo-banners`, and `merch-images` in the backend back-office API.
- [ ] **Performance & Observability**: Add Micrometer/Prometheus metrics, structured JSON logging with request correlation IDs, and DB query latency checks for peak-hour POS/KDS traffic.
- [ ] **Security Hardening**: Add rate limiting on `/api/v1/auth/verify-manager-pin` and lockout backoff after repeated invalid manager PIN attempts.
