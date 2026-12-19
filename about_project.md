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

### Phase 2 — Localization (EN/ID), Auth & Role Routing, POS Register, Cash Drawer, Waste & Live KDS

1. **Shared EN/ID Localization (`ramu_core`)**
   - Configured `flutter_localizations` + `intl` + `l10n.yaml` generating `RamuLocalizations` directly into `lib/l10n/ramu_localizations.dart` (no deprecated `synthetic-package`).
   - Full English (`app_en.arb`) and Bahasa Indonesia (`app_id.arb`) resource bundles exported from `ramu_core.dart` and wired into `apps/pos`, `apps/mobile`, and `apps/admin` with live `localeProvider` EN/ID toggle buttons. Zero user-facing UI strings hardcoded in Dart widgets.

2. **Backend Phase 2 Additions & Tests**
   - `GET /api/v1/pos/outlets/{outletId}/orders` (optional `status` filter, latest 100 orders) for POS Open Orders management.
   - `GET /api/v1/pos/inventory-items` returning active master inventory items so staff roles can log waste without admin privileges.
   - `DevAuthController` (`@Profile("dev")` only): `POST /api/v1/public/dev-token` minting HS256 JWTs for seeded emails during local development without Supabase credentials.
   - Added `PosOrdersAndWasteQueryIntegrationTest` (6/6 real-PostgreSQL integration tests green).

3. **Auth Controller, Expanded API Client & Realtime (`ramu_core`)**
   - Added typed DTOs (`MeResponseDto`, `StaffProfileDto`, `CustomerProfileDto`, `OutletMenuDto`, `DiningTableDto`, `OrderDetailDto`, `CashSessionDto`, `PaymentCaptureResultDto`, `LowStockAlertDto`, `KdsTicketDto`, `InventoryItemDto`), `IdempotencyKey` (secure UUID v4), and `CurrencyFormatter` (`intl`).
   - `AuthController` (`Notifier<AuthSessionState>`) supporting both Supabase Auth (`signInWithPassword`) and local dev quick login (`devLogin`), automatically hydrating `GET /api/v1/me` and syncing bearer tokens into `RamuApiClient`.
   - `KdsRealtimeService` subscribing to read-only `public.order_status_events` `INSERT`s filtered by `outlet_id` when Supabase is initialized (gracefully falling back to 10s polling otherwise).

4. **POS / Waiter / KDS Tablet App (`clients/apps/pos`)**
   - **Login & Role Routing**: Email/password login + dev quick-login chips when unconfigured; role-aware landing tab (`barista`/`kitchen` -> `KDS`; `cashier`/`waiter`/`manager`/`owner` -> `POS`); outlet switcher unlocked for HQ owners (`outletId == null`).
   - **POS Register (`PosRegisterView`)**: Responsive two-pane tablet split (>= 900px) / mobile bottom-sheet cart; category chips; menu cards with effective price, override strikethrough, and disabled `86 / Sold Out` state; `ModifierPickerDialog`; `Dine-In` / `Pickup` + dining table dropdown; coupon & order notes; server-pricing disclaimer; idempotent `Submit Order` and `Submit & Pay`.
   - **Open Orders & Manager Void (`OpenOrdersView`, `ManagerPinDialog`)**: Filter by status (`All`, `Pending Payment`, `Queued`, `Preparing`, `Ready`), `Pay Now` for unpaid orders, and manager-PIN-protected `Void` calling `POST /api/v1/pos/orders/{id}/void`.
   - **Split Payment (`SplitPaymentDialog`)**: Displays authoritative server subtotal/discount/tax/total, dynamic payment legs (`cash`, `card`, `ewallet_qr`, `store_credit`), `Fill Remaining`, single `Idempotency-Key` reused across retries, attaches active `cashSessionId` for cash legs, and renders receipt summary with `pointsEarned` and `lowStockAlerts`.
   - **Cash Drawer & Waste Logging (`CashDrawerDialog`, `WasteLogDialog`)**: Open/close drawer reconciliation showing `expectedCash`, `actualCash`, and `variance`; quick waste logging linked to active inventory items.
   - **Live KDS Board (`KdsBoardView`)**: Station filters (`All`, `Bar`, `Kitchen`, `Retail`), `Realtime Live` vs `Auto-Poll 10s` badge, elapsed minutes, modifier & note display, single-tap status advancement (`queued -> preparing -> ready -> served`) with snackbar celebration on parent order roll-up to `ready`.
   - Covered by widget tests (`apps/pos/test/widget_test.dart`): login EN/ID toggle, cashier POS + 86 block + split payment w/ points & low-stock alerts, barista KDS landing + station filter + item status advance.

### Phase 3 — Customer Mobile App UI (`ramu_core` + `apps/mobile`)

1. **Shared `ramu_core` Customer Extensions**
   - Added DTOs: `PromoDto`, `RewardDto`, `CustomerCouponDto`, `LoyaltyLedgerEntryDto`, `CustomerLoyaltyDto` (parses `PageResponse` ledger items), `ReservationDto`, `CreateReservationPayload`.
   - Added `CustomerOrderRealtimeService` subscribing read-only to `public.order_status_events` scoped by `customer_auth_user_id`.
   - Expanded `RamuApiClient` with customer endpoints (`fetchPromos`, `fetchPublicRewards`, `fetchCustomerLoyalty`, `redeemReward`, `createCustomerOrder`, `fetchCustomerOrders`, `getCustomerOrder`, `createCustomerReservation`, `fetchCustomerReservations`).
   - Added `signUpWithSupabase` to `AuthController`.
   - Expanded EN/ID localization (`app_en.arb` & `app_id.arb`) covering all customer navigation, checkout, promo, loyalty, coupon, order tracking, and reservation copy. Zero hardcoded UI strings.
   - Added `ramu_core` unit tests covering `PromoDto`, `CustomerLoyaltyDto`, `RewardDto`, and `CreateReservationPayload`.

2. **Customer Mobile App (`clients/apps/mobile`)**
   - **Shell & Auth (`MobileShellScreen`, `CustomerAuthSheet`)**: 5-tab Material 3 `NavigationBar` (`Menu`, `Promos`, `Rewards`, `Orders`, `Reserve`), live EN/ID toggle, guest browsing on Menu/Promos/Rewards catalog, and modal Sign In / Sign Up sheet (Supabase Auth when configured; dev quick-login for `member@ramu.cafe` when unconfigured).
   - **Outlet Selector & Menu (`MobileMenuTab`, `MobileModifierSheet`)**: Active outlet header with picker modal (switching outlets clears cart), category chips, effective price & override strikethrough, disabled `86 / Sold Out` cards, and grouped modifier bottom sheet.
   - **Cart & Checkout (`MobileCartCheckoutSheet`)**: `Pickup` / `Dine-In` segmented selector (no delivery yet), table dropdown for Dine-In, line qty steppers, available coupon dropdown + manual code entry, order notes, estimated subtotal + server-pricing disclaimer, idempotent `POST /api/v1/customer/orders` (`channel: mobile_app`), and Order Placed confirmation dialog with authoritative server totals & pay-at-counter note.
   - **Promos (`MobilePromosTab`)**: Pull-to-refresh feed displaying active global and outlet-scoped promos with valid-until dates.
   - **Loyalty, Rewards & Coupons (`MobileRewardsTab`)**: Balance hero card + 3-section switcher (`Catalog`, `My Coupons`, `History`). Supports atomic `redeemReward` with confirmation dialog, coupon wallet with one-tap `Apply to Cart`, and immutable points ledger history.
   - **Live Order Tracking (`MobileOrdersTab`)**: Realtime `order_status_events` subscription when Supabase is active, pull-to-refresh list, points-earned tag, and order detail modal showing items & modifiers.
   - **Table Reservations (`MobileReservationsTab`)**: Customer reservation list with status badges and bottom-sheet booking form (prefilled guest name/phone, party size stepper, date/time pickers, optional table picker, notes).
   - Covered by 4 widget tests (`apps/mobile/test/widget_test.dart`): EN/ID toggle, 86 block + coupon checkout, reward redemption, promos & reservation booking.

### Phase 4 — Management Back-Office UI (`backend` + `ramu_core` + `apps/admin`)

1. **Backend Admin Additions & Tests**
   - `GET /api/v1/admin/purchase-orders` and `GET /api/v1/admin/stock-transfers` (optional `outletId` filter) in `InventoryController` / `InventoryService`.
   - `DELETE /api/v1/admin/menu/recipes/{id}` for BOM maintenance.
   - Added `AdminSupplyChainAndPnlIntegrationTest` verifying PO receive -> stock increment + `inventory_purchase` expense -> P&L aggregation, and inter-outlet transfer `ship` -> `receive` movement across outlets (7/7 real-PostgreSQL integration tests green).

2. **Shared `ramu_core` Admin Extensions**
   - Added DTOs: `OutletStockDto`, `RecipeItemDto`, `SupplierDto`, `PurchaseOrderDto`, `StockTransferDto`, `StaffShiftDto`, `FinanceLedgerEntryDto`, `PnlCategoryRowDto`, `PnlSummaryDto`, `AuditLogDto`.
   - Expanded `RamuApiClient` with all back-office endpoints (outlets, menu 86/override/item CRUD, inventory/BOM/suppliers/POs/transfers, HR/shifts/clock-in/out, promos/rewards CRUD, finance ledger & P&L, audit logs).
   - Added full EN/ID localization (`app_en.arb` & `app_id.arb`) for every back-office screen (zero hardcoded UI copy).
   - Added unit tests covering all new admin DTOs.

3. **Back-Office Web/Desktop App (`clients/apps/admin`)**
   - **Login & Role Guard (`AdminLoginScreen`, `AdminShellScreen`)**: Supabase / dev quick-login (`owner@ramu.cafe`, `manager.scbd@ramu.cafe`), restricts access strictly to `owner`/`manager`, responsive `NavigationRail` (>= 840px) / `NavigationBar`, HQ `All Outlets` switcher for owners, EN/ID toggle.
   - **Finance & P&L (`AdminFinanceView`)**: Date-range pickers, `Total Income` / `Total Expense` / `Net Profit` KPI cards, category breakdown progress bars, manual income/expense entry dialog, and ledger feed.
   - **Inventory & Supply Chain (`AdminInventoryView`)**: 4 sub-tabs (`Stock` with low/negative stock badges & Manager-PIN adjustment + create item, `Recipes` BOM editor w/ add & delete, `Purchase Orders` w/ supplier create, PO create & receive, `Transfers` w/ create, ship & receive).
   - **Menu & 86 Matrix (`AdminMenuView`)**: Per-outlet inline 86 availability `Switch`, price override editor/clear dialog, and create menu item dialog.
   - **HR & Shifts (`AdminHrView`)**: Staff directory + add staff (BCrypt optional override PIN), shift scheduler + `Clock In` / `Clock Out`.
   - **Promos & Rewards (`AdminPromosRewardsView`)**: Global/outlet promo creation & deletion, rewards catalog & creation.
   - **Audit Logs (`AdminAuditView`)**: Filterable (`action`, `entityType`) immutable audit log list displaying timestamps and JSONB payloads.
   - Covered by 4 widget tests (`apps/admin/test/widget_test.dart`): login EN/ID toggle, P&L KPIs + manual ledger entry, low-stock + PIN stock adjust + menu 86 toggle, HR clock-in + promos + audit log JSONB payload.

### Phase 5 — Table QR Dine-In Ordering & Public Pickup Status Display Board

1. **Backend Table QR & Pickup Board APIs (`backend`)**
   - `TableQrController`:
     - `GET /api/v1/public/tables/qr/{qrToken}` resolves active `DiningTable` and `Outlet` from a QR token (`404` if missing/inactive).
     - `POST /api/v1/public/table-qr/{qrToken}/orders` derives `outletId` and `diningTableId` strictly server-side, forces `channel = table_qr` and `fulfillmentType = dine_in`, supports anonymous guest or authenticated customer, and enforces `Idempotency-Key`.
   - `GET /api/v1/public/outlets/{outletId}/pickup-board` in `KdsController` / `KdsService` returns only `{ displayCode, fulfillmentType, orderStatus, updatedAt }` grouped into `preparing` (`queued` + `preparing`) and `ready` — zero PII and zero financial fields.
   - Added `TableQrAndPickupBoardIntegrationTest` (8/8 real-PostgreSQL integration tests green).

2. **Shared `ramu_core` Extensions**
   - Added `qrToken` to `DiningTableDto`; added `TableQrContextDto`, `TableQrOrderPayload`, `PickupTicketTileDto`, and `PickupBoardDto`.
   - Expanded `RamuApiClient` (`resolveTableQr`, `createTableQrOrder`, `fetchPickupBoard`).
   - Added full EN/ID ARB strings (`app_en.arb` & `app_id.arb`) for Table QR and Pickup Board (zero hardcoded UI copy).
   - Added unit tests in `ramu_core_test.dart`.

3. **Mobile Table QR Flow (`clients/apps/mobile`)**
   - QR button in `MobileShellScreen` AppBar opens `TableQrDialog` (also supports `--dart-define=TABLE_QR_TOKEN` startup auto-connect).
   - Active Table QR mode locks checkout to the scanned table & `dine_in`, renders a dedicated Table QR banner with `Leave` button, and allows anonymous guest ordering without a login prompt.
   - Covered by new widget test in `apps/mobile/test/widget_test.dart` (5/5 passing).

4. **Public Pickup Status Display Board (`clients/apps/pos`)**
   - Standalone kiosk `PickupBoardScreen` launched directly from `PosLoginScreen` (no login required) or from `PosShellScreen` AppBar.
   - Responsive two-column TV/kiosk layout (`Preparing` vs `Ready for Pickup`), outlet dropdown, fulfillment filters (`All`, `Pickup`, `Dine-In`), EN/ID toggle, and 10s auto-poll with clean timer disposal.
   - Covered by new widget test in `apps/pos/test/widget_test.dart` (4/4 passing).

### Phase 6 — UX & Platform Polish

1. **Camera QR Scanner Integration (`apps/mobile` + `ramu_core`)**
   - Added `mobile_scanner: ^7.0.0` (resolved `7.5.1`) to `clients/apps/mobile/pubspec.yaml` and integrated live QR camera scanning inside `TableQrDialog` alongside always-available manual token entry.
   - Created `table_qr_parser.dart` (`extractTableQrToken`) supporting raw tokens, query-parameter URLs (`token`, `qrToken`, `qr`, `tableQr`), path URLs, and deep links (e.g. `ramu://table/...`). Also used on manual submission so pasted QR URLs resolve cleanly.
   - Built `_LiveMobileQrScanner` using `MobileScannerController` (`DetectionSpeed.noDuplicates`, `BarcodeFormat.qrCode`), scan reticle overlay, torch toggle (hidden when unavailable), camera switch button (hidden on single-camera devices), and 2-argument `errorBuilder` handling `permissionDenied` and unsupported/unavailable hardware with clear fallback instructions.
   - Added duplicate-failure guard (`_lastFailedToken`) so holding the camera on an invalid QR code does not spam the API; surfaces a localized `Scan Again` action to clear the guard and retry.
   - Scoped live camera launch behind `Scan QR with Camera` (`initialCameraOpen = false`) and platform check (`Web`, `Android`, `iOS`, `macOS`) with `tableQrScannerBuilderProvider` for deterministic widget testing.
   - Added EN/ID localization keys (`tableQrOpenCameraAction`, `tableQrCloseCameraAction`, `tableQrCameraHint`, `tableQrCameraPermissionDenied`, `tableQrCameraUnavailable`, `tableQrToggleTorch`, `tableQrSwitchCamera`, `tableQrScanAgain`) in `ramu_core`.
   - Covered by unit tests (`test/table_qr_parser_test.dart`) and widget tests (`test/widget_test.dart`: valid URL scan -> anonymous dine-in order, invalid scan duplicate-loop guard + `Scan Again` retry).

---

## Todo List (Next Phases)

- [ ] **Customer Menu/Promo Storage Images**: Render public Supabase Storage thumbnails from `menu-images`, `promo-banners`, and `merch-images` buckets via `CachedNetworkImage` with graceful placeholder fallbacks.
- [ ] **Pickup Board Realtime Subscription**: Upgrade `PickupBoardScreen` to use Supabase Realtime broadcast / `order_status_events` push when a safe anonymous kiosk channel is enabled.
- [ ] **POS Receipt Printing & Hold/Park UX**: Add thermal ESC/POS / browser print preview receipt layout and quick order-note templates for peak cafe rush hours.
- [ ] **POS Shift Clock-In/Out Quick Bar**: Surface active `staff_shifts` clock-in/out action directly inside the POS shell header using existing `/api/v1/pos/shifts/{id}/clock-in|out` endpoints.
- [ ] **KDS Audio Chime & Ticket Age Urgency Colors**: Add configurable chime on new `order_status_events` insert and amber/red card borders past SLA prep thresholds (e.g. >5m bar, >10m kitchen).
- [ ] **CSV / PDF Export in Back-Office**: Add P&L summary and audit log CSV export for accounting and compliance reviews.
- [ ] **Mascot Asset Integration**: Produce SVG/Lottie mascot assets matching [MASCOT_EXPRESSIONS_AND_POSES_CATALOG.md](MASCOT_EXPRESSIONS_AND_POSES_CATALOG.md) for empty states, payment success, 86 cards, and KDS idle screens.
- [ ] **Supabase Storage Upload Endpoint**: Add signed upload URL / multipart upload service for `menu-images`, `promo-banners`, and `merch-images` in the backend back-office API.
- [ ] **Performance & Observability**: Add Micrometer/Prometheus metrics, structured JSON logging with request correlation IDs, and DB query latency checks for peak-hour POS/KDS traffic.
- [ ] **Security Hardening**: Add rate limiting on `/api/v1/auth/verify-manager-pin` and lockout backoff after repeated invalid manager PIN attempts.
