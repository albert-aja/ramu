-- ==============================================================================
-- Ramu V3: Orders, Tickets, Cash Sessions, Payments, Idempotency, Finance, Audit, Realtime
-- ==============================================================================

-- Atomic daily outlet-scoped ticket number sequence
CREATE TABLE outlet_ticket_sequences (
    outlet_id       UUID NOT NULL REFERENCES outlets(id) ON DELETE CASCADE,
    business_date   DATE NOT NULL,
    last_number     INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (outlet_id, business_date)
);

-- Cash drawer shifts for POS reconciliation
CREATE TABLE cash_sessions (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id           UUID NOT NULL REFERENCES outlets(id) ON DELETE RESTRICT,
    opened_by_staff_id  UUID NOT NULL REFERENCES staff(id) ON DELETE RESTRICT,
    closed_by_staff_id  UUID REFERENCES staff(id) ON DELETE SET NULL,
    opening_float       NUMERIC(12,2) NOT NULL CHECK (opening_float >= 0),
    expected_cash       NUMERIC(12,2),
    actual_cash         NUMERIC(12,2),
    variance            NUMERIC(12,2),
    status              VARCHAR(16) NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'closed')),
    opened_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    closed_at           TIMESTAMPTZ,
    notes               TEXT
);

CREATE UNIQUE INDEX idx_cash_sessions_open_staff
    ON cash_sessions(outlet_id, opened_by_staff_id)
    WHERE status = 'open';
CREATE INDEX idx_cash_sessions_outlet_opened ON cash_sessions(outlet_id, opened_at DESC);

-- Orders (channel & fulfillment_type designed to extend easily to delivery later)
CREATE TABLE orders (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id           UUID NOT NULL REFERENCES outlets(id) ON DELETE RESTRICT,
    business_date       DATE NOT NULL,
    ticket_number       INTEGER NOT NULL,
    display_code        VARCHAR(32) NOT NULL,
    customer_id         UUID REFERENCES customers(id) ON DELETE SET NULL,
    staff_id            UUID REFERENCES staff(id) ON DELETE SET NULL,
    dining_table_id     UUID REFERENCES dining_tables(id) ON DELETE SET NULL,
    applied_coupon_id   UUID REFERENCES customer_coupons(id) ON DELETE SET NULL,
    channel             VARCHAR(24) NOT NULL CHECK (channel IN ('mobile_app', 'pos', 'table_qr')),
    fulfillment_type    VARCHAR(24) NOT NULL CHECK (fulfillment_type IN ('dine_in', 'pickup')),
    status              VARCHAR(24) NOT NULL DEFAULT 'pending_payment'
                        CHECK (status IN ('pending_payment', 'queued', 'preparing', 'ready', 'completed', 'cancelled')),
    currency_code       VARCHAR(3) NOT NULL DEFAULT 'IDR',
    subtotal_amount     NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (subtotal_amount >= 0),
    discount_amount     NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (discount_amount >= 0),
    tax_rate            NUMERIC(6,4) NOT NULL DEFAULT 0 CHECK (tax_rate >= 0),
    tax_amount          NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (tax_amount >= 0),
    total_amount        NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    points_earned       BIGINT NOT NULL DEFAULT 0 CHECK (points_earned >= 0),
    notes               TEXT,
    idempotency_key     VARCHAR(128),
    paid_at             TIMESTAMPTZ,
    cancelled_at        TIMESTAMPTZ,
    cancel_reason       TEXT,
    version             INTEGER NOT NULL DEFAULT 0,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (outlet_id, business_date, ticket_number)
);

CREATE UNIQUE INDEX idx_orders_outlet_idempotency
    ON orders(outlet_id, idempotency_key)
    WHERE idempotency_key IS NOT NULL;
CREATE INDEX idx_orders_outlet_status_created ON orders(outlet_id, status, created_at DESC);
CREATE INDEX idx_orders_customer_created ON orders(customer_id, created_at DESC);

-- Deferred FKs from V1
ALTER TABLE loyalty_ledger
    ADD CONSTRAINT fk_loyalty_ledger_order
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE SET NULL;

ALTER TABLE customer_coupons
    ADD CONSTRAINT fk_customer_coupons_redeemed_order
    FOREIGN KEY (redeemed_order_id) REFERENCES orders(id) ON DELETE SET NULL;

-- Order line items with station & price snapshots
CREATE TABLE order_items (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id        UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    menu_item_id    UUID NOT NULL REFERENCES menu_items(id) ON DELETE RESTRICT,
    item_name       VARCHAR(140) NOT NULL,
    station         VARCHAR(16) NOT NULL CHECK (station IN ('bar', 'kitchen', 'retail')),
    kds_status      VARCHAR(16) NOT NULL DEFAULT 'queued'
                    CHECK (kds_status IN ('queued', 'preparing', 'ready', 'served')),
    qty             INTEGER NOT NULL CHECK (qty > 0),
    unit_price      NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    modifier_total  NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (modifier_total >= 0),
    line_total      NUMERIC(12,2) NOT NULL CHECK (line_total >= 0),
    notes           TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_active_kds
    ON order_items(station, kds_status, created_at)
    WHERE kds_status IN ('queued', 'preparing');

-- Order item modifier snapshots
CREATE TABLE order_item_modifiers (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_item_id       UUID NOT NULL REFERENCES order_items(id) ON DELETE CASCADE,
    modifier_option_id  UUID NOT NULL REFERENCES modifier_options(id) ON DELETE RESTRICT,
    group_name          VARCHAR(60) NOT NULL,
    modifier_name       VARCHAR(100) NOT NULL,
    price_delta         NUMERIC(12,2) NOT NULL DEFAULT 0
);

CREATE INDEX idx_order_item_modifiers_item_id ON order_item_modifiers(order_item_id);

-- Payments (supports split/multiple methods per order)
CREATE TABLE payments (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id            UUID NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
    outlet_id           UUID NOT NULL REFERENCES outlets(id) ON DELETE RESTRICT,
    cash_session_id     UUID REFERENCES cash_sessions(id) ON DELETE SET NULL,
    method              VARCHAR(24) NOT NULL CHECK (method IN ('cash', 'card', 'ewallet_qr', 'store_credit')),
    amount              NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    status              VARCHAR(16) NOT NULL DEFAULT 'paid' CHECK (status IN ('paid', 'refunded', 'voided')),
    external_ref        VARCHAR(128),
    idempotency_key     VARCHAR(128),
    actor_staff_id      UUID REFERENCES staff(id) ON DELETE SET NULL,
    paid_at             TIMESTAMPTZ NOT NULL DEFAULT now(),
    refunded_at         TIMESTAMPTZ,
    refund_reason       TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX idx_payments_order_idempotency
    ON payments(order_id, idempotency_key)
    WHERE idempotency_key IS NOT NULL;
CREATE INDEX idx_payments_order_id ON payments(order_id);
CREATE INDEX idx_payments_cash_session_id ON payments(cash_session_id);

-- Generic idempotency store for atomic endpoints (e.g., split payment capture)
CREATE TABLE idempotency_records (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    scope           VARCHAR(120) NOT NULL,
    idempotency_key VARCHAR(128) NOT NULL,
    response_status INTEGER NOT NULL,
    response_body   JSONB NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (scope, idempotency_key)
);

-- Outlet-scoped finance ledger
CREATE TABLE finance_ledger (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id       UUID NOT NULL REFERENCES outlets(id) ON DELETE RESTRICT,
    entry_type      VARCHAR(16) NOT NULL CHECK (entry_type IN ('income', 'expense')),
    category        VARCHAR(40) NOT NULL,
    amount          NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    currency_code   VARCHAR(3) NOT NULL DEFAULT 'IDR',
    entry_date      DATE NOT NULL,
    description     TEXT,
    reference_type  VARCHAR(40),
    reference_id    UUID,
    actor_staff_id  UUID REFERENCES staff(id) ON DELETE SET NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_finance_ledger_outlet_date ON finance_ledger(outlet_id, entry_date DESC);
CREATE INDEX idx_finance_ledger_type_cat ON finance_ledger(outlet_id, entry_type, category);

-- Immutable audit logs (JSONB payload)
CREATE TABLE audit_logs (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    actor_staff_id  UUID REFERENCES staff(id) ON DELETE SET NULL,
    outlet_id       UUID REFERENCES outlets(id) ON DELETE SET NULL,
    action          VARCHAR(80) NOT NULL,
    entity_type     VARCHAR(60) NOT NULL,
    entity_id       UUID,
    payload         JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_audit_logs_outlet_created ON audit_logs(outlet_id, created_at DESC);
CREATE INDEX idx_audit_logs_entity ON audit_logs(entity_type, entity_id);

-- Lightweight safe Realtime status projection (NO sensitive order financials!)
CREATE TABLE order_status_events (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id               UUID NOT NULL REFERENCES outlets(id) ON DELETE CASCADE,
    order_id                UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    customer_auth_user_id   UUID,
    display_code            VARCHAR(32) NOT NULL,
    fulfillment_type        VARCHAR(24) NOT NULL,
    order_status            VARCHAR(24) NOT NULL,
    station                 VARCHAR(16),
    item_kds_status         VARCHAR(16),
    event_type              VARCHAR(40) NOT NULL,
    payload                 JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_order_status_events_outlet_created ON order_status_events(outlet_id, created_at DESC);
CREATE INDEX idx_order_status_events_customer_created ON order_status_events(customer_auth_user_id, created_at DESC);
CREATE INDEX idx_order_status_events_order_id ON order_status_events(order_id);
