-- Per-outlet, per-day portion cap for limited specials. No row means unlimited.
CREATE TABLE outlet_menu_daily_stock (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id       UUID NOT NULL REFERENCES outlets(id) ON DELETE CASCADE,
    menu_item_id    UUID NOT NULL REFERENCES menu_items(id) ON DELETE CASCADE,
    business_date   DATE NOT NULL,
    limit_qty       INTEGER NOT NULL CHECK (limit_qty >= 0),
    sold_qty        INTEGER NOT NULL DEFAULT 0 CHECK (sold_qty >= 0),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (outlet_id, menu_item_id, business_date),
    CHECK (sold_qty <= limit_qty)
);

-- Set only when the line actually took portions, so only those are ever given back
ALTER TABLE order_items
    ADD COLUMN daily_stock_id UUID REFERENCES outlet_menu_daily_stock(id) ON DELETE SET NULL;

CREATE INDEX idx_order_items_daily_stock ON order_items(daily_stock_id) WHERE daily_stock_id IS NOT NULL;
