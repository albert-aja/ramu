# Dev Seed Notes — Ramu

When running the backend with `SPRING_PROFILES_ACTIVE=dev`, `com.ramu.config.DevDataSeeder` seeds realistic baseline data idempotently (skipped if outlet code `JKT-SCBD` already exists):

## Outlets
- `JKT-SCBD` — Ramu SCBD Flagship (`IDR`, tax `0.1100`, loyalty divisor `10000.00`)
- `JKT-KMG` — Ramu Kemang Roastery (`IDR`, tax `0.1100`, loyalty divisor `10000.00`)

## Staff Accounts (Synthetic Dev UUIDs)
Replace `auth_user_id` with real Supabase Auth user UUIDs when testing end-to-end Supabase login:
- **Owner** (`owner@ramu.cafe`, `outlet_id = NULL` HQ access) — Manager override PIN: `123456` (stored as BCrypt hash)
- **Manager** (`manager.scbd@ramu.cafe`, `JKT-SCBD`) — Manager override PIN: `123456` (stored as BCrypt hash)
- **Cashier** (`cashier.scbd@ramu.cafe`, `JKT-SCBD`)
- **Waiter** (`waiter.scbd@ramu.cafe`, `JKT-SCBD`)
- **Barista** (`barista.scbd@ramu.cafe`, `JKT-SCBD`)
- **Kitchen** (`kitchen.scbd@ramu.cafe`, `JKT-SCBD`)

> Never reuse dev PIN `123456` in production.

## Sample Data
- **Tables**: `T01`–`T04` per outlet
- **Menu Categories**: `Espresso & Coffee` (`bar`), `Pastry & Kitchen` (`kitchen`), `Beans & Merch` (`retail`)
- **Menu Items**: `Iced Oat Latte` (42,000), `Americano` (30,000), `Butter Croissant` (28,000), `House Blend 250g` (125,000) — with an outlet price override on `JKT-KMG` for `Americano` (28,000)
- **Modifiers**: `Oat Milk` (+8,000), `Less Sweet` (0), `Extra Espresso Shot` (+10,000), `Large Size` (+6,000)
- **Inventory & Recipes**: Base recipes for coffee/pastry plus modifier recipes (`Oat Milk` adds 180ml oat milk, `Extra Espresso Shot` adds 9g espresso beans)
- **Rewards**: Fixed discount coupon (`DISC10K`), percent discount coupon (`DISC15PCT`), free item (`FREE_AMERICANO`), and limited merch (`RAMU_TOTE`, stock 20)
- **Promos**: 1 global launch promo + 1 `JKT-SCBD` morning promo referencing `promo-banners/...`
- **Customer**: `member@ramu.cafe` with `100` initial points
