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

2. **Multi-Cat Mascot Asset Pack (`assets/mascots/`)**
   - Generated **10** cohesive 1:1 square JPEG mascot illustrations styled directly after `assets/mascot.jpeg` (espresso-brown `#352319` monoline outlines, chubby craft-cafe proportions, soft muted flat colors on warm cream `#F6F3EB` canvas, locale-neutral for EN/ID apps).
   - Introduced a cast of **6 distinct cat coat colors & patterns**:
     - **Calico** (sage-green apron — barista, KDS, welcome)
     - **Orange Ginger Tabby** (espresso-brown apron — cashier, Table QR host)
     - **Tuxedo Black-and-White** with round glasses (latte-beige apron — manager, finance, PIN lock)
     - **Siamese Cream-Point** (terracotta apron — kitchen chef, `86` sold out)
     - **Blue-Gray Tabby** (kraft-tan apron — inventory alert)
     - **Tortoiseshell** (olive-sage apron — rewards & loyalty celebration)
   - Saved assets under `assets/mascots/` (and mirrored into `clients/packages/ramu_core/assets/mascots/`):
     - `01_calico_barista_welcome.jpg` (welcome greeting beside steaming cup & floating coffee leaf)
     - `02_ginger_tabby_cashier_success.jpg` (payment success thumbs-up, receipt ribbon & golden stars)
     - `03_tuxedo_manager_finance.jpg` (upward green P&L line chart clipboard)
     - `04_siamese_kitchen_soldout.jpg` (sheepish empty pastry tray beside `86` chalkboard)
     - `05_gray_tabby_inventory_alert.jpg` (alert inventory clipboard beside nearly empty beans jar)
     - `06_tortie_rewards_celebrate.jpg` (celebratory coffee-bean voucher ticket & golden sparkles)
     - `07_ensemble_cat_crew_banner.jpg` (all 6 cats together behind wooden pour-over bar counter)
     - `08_calico_barista_kds_ready.jpg` (tapping brass service bell beside steaming latte tray)
     - `09_ginger_tabby_host_table_qr.jpg` (waving beside wooden A-frame table tent with QR code)
     - `11_tuxedo_manager_pin_lock.jpg` (serious trustworthy manager cat holding brass padlock & clipboard)
   - Remaining queued poses (`10`, `12`–`24`) paused after `gemini-nano-banana-3` returned `HTTP 429 RESOURCE_EXHAUSTED` (quota reset ~4h46m).
   - Updated [MASCOT_EXPRESSIONS_AND_POSES_CATALOG.md](MASCOT_EXPRESSIONS_AND_POSES_CATALOG.md) with the 6-cat cast table, generated asset inventory, and Flutter UI integration map.

3. **Customer Menu, Promo & Merch Storage Images (`ramu_core` + `apps/mobile`)**
   - Added `cached_network_image: ^3.4.1` to `clients/packages/ramu_core/pubspec.yaml`.
   - Created `storage_url.dart` (`RamuStorageBuckets` and `resolveSupabasePublicImageUrl`) resolving `menu-images`, `promo-banners`, and `merch-images` public Supabase Storage paths while preserving explicit cross-bucket prefixes (e.g., `merch-images/house-blend-250.jpg` inside Menu), URL-encoding object segments, passing through absolute `http`/`https` URLs, and returning `null` when blank or unconfigured.
   - Created reusable `RamuStorageImage` widget (`ramu_storage_image.dart`) backed by `CachedNetworkImage` with static icon placeholders (no infinite spinners), dimmed mode for 86/out-of-stock cards, `Semantics` labels, error/offline fallback icons, and injectable `ramuNetworkImageBuilderProvider` for widget tests.
   - Integrated `RamuStorageImage` into `MobileMenuTab` (56x56 thumbnails, dimmed when 86), `MobileModifierSheet` (64x64 header thumbnail), `MobilePromosTab` (120px full-width banner when `imageStoragePath` is present), and `MobileRewardsTab` (56x56 thumbnails with type-specific fallback icons for `merch`, `free_item`, and `discount_coupon`).
   - Covered by unit tests (`ramu_core/test/storage_url_test.dart`) and widget tests (`apps/mobile/test/widget_test.dart`: public Storage URL resolution across Menu/Promos/Rewards + graceful unconfigured icon fallbacks).

4. **Mascot App Integration (`ramu_core`, `apps/mobile`, `apps/pos`, `apps/admin`)**
   - Bundled all generated mascot JPEGs inside `clients/packages/ramu_core/assets/mascots/` and declared `assets/mascots/` in `ramu_core/pubspec.yaml`.
   - Added `lib/src/widgets/ramu_mascot.dart` (exported via `ramu_core.dart`) containing:
     - `RamuMascotPose` enum covering all 24 catalog moments (`01`–`09` and `11` map to unique artwork; pending poses `10`, `12`–`24` alias cleanly to the closest existing asset so every enum value resolves on disk).
     - `RamuMascot` framed square widget (`package: 'ramu_core'`, cream `#F6F3EB` backdrop, subtle outline border, optional `semanticLabel`, `Icons.pets` fallback).
     - `RamuMascotEmptyState` scroll-safe centered empty state combining `RamuMascot` with localized copy and optional subtitle/action.
   - Wired across **Customer Mobile** (`MobileMenuTab` active Table QR banner + `86` thumbnail merged cleanly with `RamuStorageImage` + empty menu, `TableQrDialog` header + camera fallback, `MobileCartCheckoutSheet` empty cart + `Order Placed`, `MobilePromosTab` empty, `MobileRewardsTab` balance hero + empty states, `MobileOrdersTab` empty, `MobileReservationsTab` empty, `CustomerAuthSheet` header).
   - Wired across **POS / KDS / Pickup Board** (`PosLoginScreen` 6-cat ensemble hero, `PosRegisterView` empty menu/cart + `86` card badge, `SplitPaymentDialog` payment success + low-stock alerts header, `ManagerPinDialog` padlock manager header, `KdsBoardView` empty queue + `ready` ticket badge, `PickupBoardScreen` column headers + empty states).
   - Wired across **Management Back-Office** (`AdminLoginScreen` header, `AdminFinanceView` `Net Profit` KPI card + empty ledger, `AdminInventoryView` low-stock rows + empty recipes/POs/transfers, `AdminMenuView` `86` item leading, `AdminAuditView` empty logs).
   - Verified with zero analyzer issues and passing tests across all 4 packages/apps (`ramu_core` 20/20 incl. asset-existence & widget tests, `mobile` 13/13, `pos` 4/4, `admin` 4/4 — **41/41** total).

### Phase 7 — Security Hardening
1. **Staff Clock-In/Out Ownership Check (`backend`, `HrService`)**
   - `POST /api/v1/pos/shifts/{id}/clock-in` and `/clock-out` used to accept any logged-in staff, so one person could clock another in or out.
   - Now allowed only for: the staff member who owns the shift, a manager of the shift's outlet (a manager with no outlet counts for all outlets), or an owner. This keeps the Back-Office HR screen working for managers and owners.
   - Anyone else gets `403` with error code `FORBIDDEN`, and the shift is left unchanged.
   - Covered by `ShiftClockOwnershipIntegrationTest` (6 cases: own shift, coworker clock-in, coworker clock-out, same-outlet manager, other-outlet manager, owner).
2. **Deny-By-Default Routing (`backend`, `SecurityConfig`)**
   - The catch-all rule was `.anyRequest().permitAll()`, so every path outside `/api/v1/**` was open. It is now `denyAll()`.
   - Public routes are listed explicitly: `/api/v1/health`, `/api/v1/public/**`, Swagger UI, `/v3/api-docs/**`, and `/actuator/health/**` (includes health probes). `/actuator/info` is no longer public.
   - Other `/api/v1/**` routes still require login. Unlisted paths return `401` without a token and `403` with one.
   - Container error dispatches stay allowed so real errors are not masked as `401`/`403`.
   - Covered by `RouteLockdownIntegrationTest`.
3. **Unknown Route Returns 404 (`backend`, `GlobalExceptionHandler`)**
   - A mistyped public or authenticated URL used to answer `500 INTERNAL_ERROR` and log a stack trace, because Spring's `NoResourceFoundException` fell into the catch-all handler.
   - It now answers `404` with error code `NOT_FOUND` in the standard API envelope. Unlisted paths outside `/api/v1/**` are still stopped by security first (`401`/`403`).
   - Covered by two more cases in `RouteLockdownIntegrationTest` (13 total).
4. **Client Mistakes Return 4xx (`backend`, `GlobalExceptionHandler`)**
   - Wrong HTTP method, unsupported content type, missing request parameter, and a bad path or query value (e.g. non-UUID id) all used to answer `500 INTERNAL_ERROR` and log a stack trace.
   - They now answer `405` (with the `Allow` header), `415`, `400`, and `400`. Spring's other built-in 4xx errors keep their own status too.
   - All use error code `VALIDATION_ERROR` in the standard API envelope, so no new client error codes are needed. Real server faults still answer `500` and are logged.
   - Covered by `ClientErrorStatusIntegrationTest` (4 cases).

### Phase 8 — Business Insights
1. **Sales & Staff Performance Dashboard (`backend` + `ramu_core` + `apps/admin`)**
   - **Where**: Back-Office → Finance now has two tabs, **Profit & Loss** (as before) and **Performance**. The outlet filter and From/To dates apply to both.
   - **Sales by day and hour**: heatmap of weekday rows by hour columns, darker meaning more sales, with a Low–High key and a tooltip per cell (day, hour, sales, order count). Hours follow the outlet's timezone.
   - **Top items**: up to 10 menu items ranked by quantity sold, with quantity and item sales (before discount and tax).
   - **Staff productivity**: table of orders, sales, clocked hours and sales per hour. Sales count for the staff member who created the order; mobile and QR orders count in the heatmap and top items only. Staff with a clocked shift but no sales are listed too. Sales per hour shows `—` when no hours were clocked.
   - **What counts as a sale**: a fully paid order that is not cancelled; refunded and voided payments are left out. The date range uses the order's business date.
   - **API**: `GET /api/v1/admin/finance/performance?outletId&fromDate&toDate` for owners and managers. A manager assigned to an outlet only sees that outlet (`403` for any other).
   - All labels are in English and Indonesian ARB files.
   - Covered by `SalesPerformanceIntegrationTest` (4 cases) and a new admin widget test.

### Phase 9 — Peak-Hour Stock Safety (`backend` + `ramu_core` + `apps/admin` + `apps/pos` + `apps/mobile`)

- **Daily Portion Cap for Limited Specials**: A manager or owner sets how many portions of a menu item are left to sell today, per outlet. No cap means unlimited.
  - **Data**: `V4__daily_portion_cap.sql` adds `outlet_menu_daily_stock` (outlet, item, business date in outlet timezone, `limit_qty`, `sold_qty`, `CHECK (sold_qty <= limit_qty)`) and `order_items.daily_stock_id`, which marks the lines that actually took portions.
  - **Reservation**: Portions are taken when the order is created (not at payment) with one conditional `UPDATE ... RETURNING`, so parallel orders cannot oversell. Lines of one item are summed, items are processed in id order to avoid deadlocks, and a short stock rolls back the whole order with `409 DAILY_LIMIT_REACHED`.
  - **Modify / void**: Modifying an unpaid order moves only the difference. Voiding returns portions while the order is `pending_payment` or `queued`; once the kitchen has started, portions stay used. A refund alone does not return portions.
  - **Orders taken before the cap**: They are not counted and never give portions back, so the number entered means "left from now".
  - **Unpaid order expiry**: `OrderExpiryJob` runs every minute and cancels `pending_payment` orders older than 15 minutes (`ramu.orders.unpaid-hold-minutes`) that hold capped portions. Orders without capped items are never expired.
  - **API**: `PUT /api/v1/admin/outlets/{outletId}/menu-items/{itemId}/daily-cap` `{ "portionsLeft": n }`, `DELETE` on the same path to remove the cap. Outlet menu responses carry `portionsLeft` (null when uncapped). Caps reset each business day.
  - **Admin UI**: `Daily cap` button on each item in Menu & 86, with the remaining count in the item subtitle.
  - **POS & mobile (incl. table QR)**: Cards show "N left today" or "Sold out today" (EN/ID) and block ordering at zero. The menu refreshes after an order, and on a sold-out rejection with a localized message. Counts are not pushed live to other devices.
  - **Deploy note**: Run the updated `supabase/rls_policies.sql` so RLS is enabled on `outlet_menu_daily_stock`.
- **Stock Race Fixes**: Purchase order receive and stock transfer ship/receive now lock their row `FOR UPDATE` before checking status, so a double click cannot move stock or book the expense twice. First-ever stock movements use `INSERT ... ON CONFLICT DO NOTHING` before locking.
- **Tests**: `StockRaceIntegrationTest` (3) and `DailyCapIntegrationTest` (9) run parallel calls against real PostgreSQL; POS, mobile and admin widget tests cover the new labels and dialog.

### Phase 9 — Matte Cream Redesign
1. **Shared minimalist theme (`ramu_core`, all three apps)**
   - `RamuTheme` (`lib/src/theme/ramu_theme.dart`): matte cream is the main color on canvas, cards, bars, sheets and dialogs; deep green is only an accent (primary buttons, selected chips, add button); caramel marks points and location.
   - Flat surfaces with thin borders instead of shadows, rounded corners, consistent buttons, inputs, chips and navigation. Debug banner removed. Colors are defined in this one file.
   - Login headings are centred on POS and Back-Office.
2. **Customer app home (`apps/mobile`, Menu tab)**
   - Cream header with outlet (or table from QR), headline, and a new search over item names and descriptions.
   - Latest promo card (opens Promos) and, for signed-in members, a points card (opens Rewards). Both are hidden while searching.
   - Category pills and a photo-first two-column grid for food and drinks; sold-out items are dimmed. Floating cart bar shows item count and estimated total.
3. **Item sheet and Rewards (`apps/mobile`)**
   - Large photo, name and price, options as tappable chips, and a fixed bottom bar with quantity and a live total on **Add to Order**.
   - Larger points balance card.
   - New strings are in the English and Indonesian ARB files.
4. **POS register, kitchen and pickup screens (`apps/pos`)**
   - Register: search by item name, photo-first product cards, and a mascot in the photo area for sold-out items.
   - Kitchen (KDS): each ticket has a top color band by order status (preparing orange, ready green, otherwise grey), larger ticket number and item names, and solid action buttons that are easier to tap.
   - Open Orders and Pickup Board take the new theme without layout changes.
5. **Back-Office layout (`apps/admin`)**
   - Every section has a page title, and content is capped at a readable width on wide screens. The sidebar has the manager mascot on top and a wider expanded state.
   - Finance: equal-width summary cards with larger numbers, and the category breakdown in its own card. Performance groups the heatmap, top items and staff table into cards, with larger heatmap cells.
   - Inventory, Menu, HR, Promos and Audit Logs keep their content and take the new theme and width.

---

## Todo List (Next Phases)

- [ ] **Pickup Board Realtime Subscription**: Upgrade `PickupBoardScreen` to use Supabase Realtime broadcast / `order_status_events` push when a safe anonymous kiosk channel is enabled.
- [ ] **POS Receipt Printing & Hold/Park UX**: Add thermal ESC/POS / browser print preview receipt layout and quick order-note templates for peak cafe rush hours.
- [ ] **POS Shift Clock-In/Out Quick Bar**: Surface active `staff_shifts` clock-in/out action directly inside the POS shell header using existing `/api/v1/pos/shifts/{id}/clock-in|out` endpoints.
- [ ] **KDS Audio Chime & Ticket Age Urgency Colors**: Add configurable chime on new `order_status_events` insert and amber/red card borders past SLA prep thresholds (e.g. >5m bar, >10m kitchen).
- [ ] **CSV / PDF Export in Back-Office**: Add P&L summary and audit log CSV export for accounting and compliance reviews.
- [ ] **Remaining Mascot Poses (`10`, `12`–`24`)**: Generate the remaining 14 queued cat mascot illustrations in [MASCOT_EXPRESSIONS_AND_POSES_CATALOG.md](MASCOT_EXPRESSIONS_AND_POSES_CATALOG.md) once `gemini-nano-banana-3` quota resets, copy into `clients/packages/ramu_core/assets/mascots/`, and swap their aliases in `RamuMascotPose` to the unique files.
- [ ] **Mascot Transparent PNG/WebP Optimization**: Convert `assets/mascots/*.jpg` to transparent-background compressed WebP/SVG assets so mascots blend cleanly on dark-mode surfaces, tinted cards, and smaller mobile bundles.
- [ ] **Supabase Storage Upload Endpoint**: Add signed upload URL / multipart upload service for `menu-images`, `promo-banners`, and `merch-images` in the backend back-office API.
- [ ] **Performance & Observability**: Add Micrometer/Prometheus metrics, structured JSON logging with request correlation IDs, and DB query latency checks for peak-hour POS/KDS traffic.
- [ ] **Outlet Scope Enforcement on POS Endpoints**: Several `@PreAuthorize("hasRole('STAFF')")` endpoints accept `outletId` / `orderId` without checking the caller is assigned to that outlet. Add shared outlet-access guard and integration tests for cross-outlet denial.
- [ ] **Per-User Manager PIN + Lockout**: `ManagerPinService` checks PIN against every owner/manager hash (BCrypt loop, costly under load) and has no attempt limit. Move to per-user PIN verification with failed-attempt counter, temporary lock, rate limit on `/api/v1/auth/verify-manager-pin`, and audit entry on each failure.
- [ ] **Table QR Token Hardening**: Guest `POST /api/v1/public/table-qr/{token}/orders` has no rate limit, and dev seeder builds tokens from outlet code + 8-char UUID prefix. Generate full-entropy random tokens (32+ bytes), add per-IP/per-token rate limit, and allow rotation when a QR is reprinted.
- [ ] **Dev-Only Seed Credentials Guard**: `DevDataSeeder` seeds all staff with the same PIN `123456`. Keep seeder behind `dev` profile only, add startup check that refuses to run seeder outside `dev`/`test`, and randomize PINs per run.
- [ ] **Audit Log Coverage Gaps**: Audit writes exist for orders, payments, inventory, loyalty, and auth, but not for `FinanceService` manual ledger entries, HR staff/shift edits, menu/price changes, or promo edits. Add audit hooks so price and money changes are traceable.
- [ ] **Customer Order Split Bill & Tip**: Let dine-in table guests split one bill by item or equal share and add optional tip line. Reuse existing `split_payment_dialog` logic on POS and expose in mobile checkout (EN/ID strings in ARB files).
- [ ] **Reservation Reminders**: Send push or in-app reminder to customers before reservation time and auto-release table if no-show after grace period. Status set already exists in `ReservationService`; needs scheduler + notification endpoint.
- [ ] **Refund Dialog in POS**: Backend already has `POST /payments/{paymentId}/refund` (manager PIN + reason, full refund only), but no Flutter client calls it. Add POS refund dialog (EN/ID strings in ARB files), then consider partial-amount refunds in `PaymentService.refundPayment`.
- [ ] **Offline POS Order Queue**: POS needs network to create orders. Queue orders locally with idempotency keys (`IdempotencyService` already supports them) and sync when connection returns. Show pending badge in POS header.
- [ ] **Live Portion Counts**: POS and mobile see remaining portions only after a refresh. Push `outlet_menu_daily_stock` changes over Supabase Realtime.
- [ ] **Backend Test Gaps for Security Paths**: Integration tests cover pricing, PIN override, KDS, and table QR, but no tests for cross-outlet access denial. Add these before the remaining hardening changes land.
- [ ] **Menu Photography & Headline Font**: The redesign is built around photos; upload real food and drink images (needs the Storage upload endpoint). Optionally bundle a serif font for headlines.
