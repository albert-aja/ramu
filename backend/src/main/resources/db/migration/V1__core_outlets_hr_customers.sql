-- ==============================================================================
-- Ramu V1: Core Outlets, HR/Staff, Shifts, Customers, Loyalty, Rewards & Promos
-- ==============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Outlets & per-outlet operational config
CREATE TABLE outlets (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code                VARCHAR(32) NOT NULL UNIQUE,
    name                VARCHAR(120) NOT NULL,
    address             TEXT,
    timezone            VARCHAR(64) NOT NULL DEFAULT 'Asia/Jakarta',
    currency_code       VARCHAR(3) NOT NULL DEFAULT 'IDR',
    tax_rate            NUMERIC(6,4) NOT NULL DEFAULT 0.1100 CHECK (tax_rate >= 0 AND tax_rate <= 1),
    loyalty_earn_divisor NUMERIC(12,2) NOT NULL DEFAULT 10000.00 CHECK (loyalty_earn_divisor > 0),
    is_active           BOOLEAN NOT NULL DEFAULT true,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Staff (linked to Supabase Auth sub via auth_user_id)
CREATE TABLE staff (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_user_id    UUID UNIQUE,
    outlet_id       UUID REFERENCES outlets(id) ON DELETE SET NULL,
    full_name       VARCHAR(120) NOT NULL,
    email           VARCHAR(160) NOT NULL UNIQUE,
    pin_hash        VARCHAR(255),
    role            VARCHAR(32) NOT NULL CHECK (role IN ('owner', 'manager', 'cashier', 'waiter', 'barista', 'kitchen')),
    pay_type        VARCHAR(16) NOT NULL CHECK (pay_type IN ('hourly', 'monthly')),
    pay_rate        NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (pay_rate >= 0),
    is_active       BOOLEAN NOT NULL DEFAULT true,
    hired_date      DATE NOT NULL DEFAULT CURRENT_DATE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_staff_outlet_id ON staff(outlet_id);
CREATE INDEX idx_staff_role_active ON staff(role, is_active);

-- Staff scheduling & clock-in/out
CREATE TABLE staff_shifts (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    staff_id            UUID NOT NULL REFERENCES staff(id) ON DELETE CASCADE,
    outlet_id           UUID NOT NULL REFERENCES outlets(id) ON DELETE CASCADE,
    scheduled_start     TIMESTAMPTZ NOT NULL,
    scheduled_end       TIMESTAMPTZ NOT NULL,
    actual_clock_in     TIMESTAMPTZ,
    actual_clock_out    TIMESTAMPTZ,
    status              VARCHAR(24) NOT NULL DEFAULT 'scheduled'
                        CHECK (status IN ('scheduled', 'clocked_in', 'completed', 'absent', 'cancelled')),
    notes               TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (scheduled_end > scheduled_start)
);

CREATE INDEX idx_staff_shifts_staff_sched ON staff_shifts(staff_id, scheduled_start DESC);
CREATE INDEX idx_staff_shifts_outlet_status ON staff_shifts(outlet_id, status);

-- Customers (auth_user_id nullable for POS walk-in profiles)
CREATE TABLE customers (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_user_id    UUID UNIQUE,
    full_name       VARCHAR(120) NOT NULL,
    phone           VARCHAR(32),
    email           VARCHAR(160),
    points_balance  BIGINT NOT NULL DEFAULT 0 CHECK (points_balance >= 0),
    version         INTEGER NOT NULL DEFAULT 0,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_customers_email ON customers(email);
CREATE INDEX idx_customers_phone ON customers(phone);

-- Rewards catalog (free_menu_item_id FK added in V2 after menu_items exists)
CREATE TABLE rewards (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code                VARCHAR(40) NOT NULL UNIQUE,
    name                VARCHAR(140) NOT NULL,
    description         TEXT,
    reward_type         VARCHAR(24) NOT NULL CHECK (reward_type IN ('discount_coupon', 'free_item', 'merch')),
    points_cost         BIGINT NOT NULL CHECK (points_cost > 0),
    discount_type       VARCHAR(16) CHECK (discount_type IN ('fixed', 'percent')),
    discount_value      NUMERIC(12,2) CHECK (discount_value IS NULL OR discount_value >= 0),
    free_menu_item_id   UUID,
    image_storage_path  TEXT,
    stock_limit         INTEGER CHECK (stock_limit IS NULL OR stock_limit >= 0),
    stock_remaining     INTEGER CHECK (stock_remaining IS NULL OR stock_remaining >= 0),
    valid_days          INTEGER NOT NULL DEFAULT 30 CHECK (valid_days > 0),
    is_active           BOOLEAN NOT NULL DEFAULT true,
    version             INTEGER NOT NULL DEFAULT 0,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Immutable loyalty ledger (order_id FK added in V3)
CREATE TABLE loyalty_ledger (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id     UUID NOT NULL REFERENCES customers(id) ON DELETE RESTRICT,
    outlet_id       UUID REFERENCES outlets(id) ON DELETE SET NULL,
    order_id        UUID,
    reward_id       UUID REFERENCES rewards(id) ON DELETE SET NULL,
    entry_type      VARCHAR(16) NOT NULL CHECK (entry_type IN ('earn', 'redeem', 'expire', 'adjust')),
    points_delta    BIGINT NOT NULL,
    balance_after   BIGINT NOT NULL CHECK (balance_after >= 0),
    reason          TEXT,
    actor_staff_id  UUID REFERENCES staff(id) ON DELETE SET NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_loyalty_ledger_customer_created ON loyalty_ledger(customer_id, created_at DESC);
CREATE INDEX idx_loyalty_ledger_order_id ON loyalty_ledger(order_id);

-- Issued customer coupons (free_menu_item_id FK added in V2, redeemed_order_id FK in V3)
CREATE TABLE customer_coupons (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code                VARCHAR(40) NOT NULL UNIQUE,
    customer_id         UUID NOT NULL REFERENCES customers(id) ON DELETE RESTRICT,
    reward_id           UUID NOT NULL REFERENCES rewards(id) ON DELETE RESTRICT,
    reward_type         VARCHAR(24) NOT NULL CHECK (reward_type IN ('discount_coupon', 'free_item', 'merch')),
    discount_type       VARCHAR(16) CHECK (discount_type IN ('fixed', 'percent')),
    discount_value      NUMERIC(12,2) CHECK (discount_value IS NULL OR discount_value >= 0),
    free_menu_item_id   UUID,
    status              VARCHAR(16) NOT NULL DEFAULT 'available' CHECK (status IN ('available', 'used', 'expired')),
    redeemed_order_id   UUID,
    expires_at          TIMESTAMPTZ NOT NULL,
    used_at             TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_customer_coupons_customer_status ON customer_coupons(customer_id, status);
CREATE INDEX idx_customer_coupons_reward_id ON customer_coupons(reward_id);

-- Promo news (global if outlet_id IS NULL, else outlet-scoped)
CREATE TABLE promos (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id           UUID REFERENCES outlets(id) ON DELETE CASCADE,
    title               VARCHAR(160) NOT NULL,
    body                TEXT NOT NULL,
    image_storage_path  TEXT,
    starts_at           TIMESTAMPTZ NOT NULL,
    ends_at             TIMESTAMPTZ,
    is_active           BOOLEAN NOT NULL DEFAULT true,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (ends_at IS NULL OR ends_at > starts_at)
);

CREATE INDEX idx_promos_outlet_active ON promos(outlet_id, is_active, starts_at, ends_at);
