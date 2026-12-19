-- ==============================================================================
-- Ramu V2: Menu, Modifiers, Outlet Overrides, Inventory/BOM, Supply Chain, Tables
-- ==============================================================================

-- Menu categories mapped to KDS prep stations
CREATE TABLE menu_categories (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(100) NOT NULL,
    station         VARCHAR(16) NOT NULL CHECK (station IN ('bar', 'kitchen', 'retail')),
    sort_order      INTEGER NOT NULL DEFAULT 0,
    is_active       BOOLEAN NOT NULL DEFAULT true,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Base menu items
CREATE TABLE menu_items (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    category_id         UUID NOT NULL REFERENCES menu_categories(id) ON DELETE RESTRICT,
    sku                 VARCHAR(40) NOT NULL UNIQUE,
    name                VARCHAR(140) NOT NULL,
    description         TEXT,
    base_price          NUMERIC(12,2) NOT NULL CHECK (base_price >= 0),
    image_storage_path  TEXT,
    is_active           BOOLEAN NOT NULL DEFAULT true,
    sort_order          INTEGER NOT NULL DEFAULT 0,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_menu_items_category_id ON menu_items(category_id);

-- Deferred FKs from V1
ALTER TABLE rewards
    ADD CONSTRAINT fk_rewards_free_menu_item
    FOREIGN KEY (free_menu_item_id) REFERENCES menu_items(id) ON DELETE SET NULL;

ALTER TABLE customer_coupons
    ADD CONSTRAINT fk_customer_coupons_free_menu_item
    FOREIGN KEY (free_menu_item_id) REFERENCES menu_items(id) ON DELETE SET NULL;

-- Modifier options grouped by category (e.g., milk, sweetness, size, add_shot)
CREATE TABLE modifier_options (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_name      VARCHAR(60) NOT NULL,
    name            VARCHAR(100) NOT NULL,
    price_delta     NUMERIC(12,2) NOT NULL DEFAULT 0,
    is_active       BOOLEAN NOT NULL DEFAULT true,
    sort_order      INTEGER NOT NULL DEFAULT 0,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_modifier_options_group ON modifier_options(group_name, sort_order);

-- Links menu items to allowed modifiers
CREATE TABLE menu_item_modifier_links (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    menu_item_id        UUID NOT NULL REFERENCES menu_items(id) ON DELETE CASCADE,
    modifier_option_id  UUID NOT NULL REFERENCES modifier_options(id) ON DELETE CASCADE,
    UNIQUE (menu_item_id, modifier_option_id)
);

CREATE INDEX idx_miml_modifier_option_id ON menu_item_modifier_links(modifier_option_id);

-- Outlet-level 86 toggle and price override
CREATE TABLE outlet_menu_availability (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id       UUID NOT NULL REFERENCES outlets(id) ON DELETE CASCADE,
    menu_item_id    UUID NOT NULL REFERENCES menu_items(id) ON DELETE CASCADE,
    is_available    BOOLEAN NOT NULL DEFAULT true,
    price_override  NUMERIC(12,2) CHECK (price_override IS NULL OR price_override >= 0),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (outlet_id, menu_item_id)
);

CREATE INDEX idx_oma_outlet_available ON outlet_menu_availability(outlet_id, is_available);
CREATE INDEX idx_oma_menu_item_id ON outlet_menu_availability(menu_item_id);

-- Master inventory items
CREATE TABLE inventory_items (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sku             VARCHAR(40) NOT NULL UNIQUE,
    name            VARCHAR(140) NOT NULL,
    item_type       VARCHAR(24) NOT NULL CHECK (item_type IN ('ingredient', 'packaging', 'merch')),
    unit            VARCHAR(12) NOT NULL CHECK (unit IN ('g', 'ml', 'pcs')),
    reorder_point   NUMERIC(12,3) NOT NULL DEFAULT 0 CHECK (reorder_point >= 0),
    unit_cost       NUMERIC(12,4) NOT NULL DEFAULT 0 CHECK (unit_cost >= 0),
    is_active       BOOLEAN NOT NULL DEFAULT true,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Per-outlet inventory on hand (intentionally NO CHECK >= 0 so rush-hour sales never block!)
CREATE TABLE outlet_inventory (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id           UUID NOT NULL REFERENCES outlets(id) ON DELETE CASCADE,
    inventory_item_id   UUID NOT NULL REFERENCES inventory_items(id) ON DELETE RESTRICT,
    qty_on_hand         NUMERIC(14,3) NOT NULL DEFAULT 0,
    version             INTEGER NOT NULL DEFAULT 0,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (outlet_id, inventory_item_id)
);

CREATE INDEX idx_outlet_inventory_item_id ON outlet_inventory(inventory_item_id);

-- Recipe / BOM linking base menu item OR modifier option (exclusive XOR) to inventory item
CREATE TABLE recipe_items (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    menu_item_id        UUID REFERENCES menu_items(id) ON DELETE CASCADE,
    modifier_option_id  UUID REFERENCES modifier_options(id) ON DELETE CASCADE,
    inventory_item_id   UUID NOT NULL REFERENCES inventory_items(id) ON DELETE RESTRICT,
    qty_required        NUMERIC(12,3) NOT NULL CHECK (qty_required > 0),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK ((menu_item_id IS NOT NULL AND modifier_option_id IS NULL)
        OR (menu_item_id IS NULL AND modifier_option_id IS NOT NULL))
);

CREATE INDEX idx_recipe_items_menu_item ON recipe_items(menu_item_id) WHERE menu_item_id IS NOT NULL;
CREATE INDEX idx_recipe_items_modifier ON recipe_items(modifier_option_id) WHERE modifier_option_id IS NOT NULL;
CREATE INDEX idx_recipe_items_inventory_item ON recipe_items(inventory_item_id);

-- Immutable inventory movement audit log
CREATE TABLE inventory_movements (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id           UUID NOT NULL REFERENCES outlets(id) ON DELETE RESTRICT,
    inventory_item_id   UUID NOT NULL REFERENCES inventory_items(id) ON DELETE RESTRICT,
    movement_type       VARCHAR(24) NOT NULL
                        CHECK (movement_type IN ('purchase_in', 'sale_deduct', 'waste', 'transfer_in', 'transfer_out', 'adjustment')),
    qty_delta           NUMERIC(14,3) NOT NULL,
    qty_after           NUMERIC(14,3) NOT NULL,
    reference_type      VARCHAR(40),
    reference_id        UUID,
    reason              TEXT,
    actor_staff_id      UUID REFERENCES staff(id) ON DELETE SET NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_inv_movements_outlet_created ON inventory_movements(outlet_id, created_at DESC);
CREATE INDEX idx_inv_movements_item_id ON inventory_movements(inventory_item_id);

-- Suppliers
CREATE TABLE suppliers (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(140) NOT NULL,
    contact_name    VARCHAR(120),
    phone           VARCHAR(40),
    email           VARCHAR(160),
    address         TEXT,
    is_active       BOOLEAN NOT NULL DEFAULT true,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Purchase Orders
CREATE TABLE purchase_orders (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    po_number           VARCHAR(40) NOT NULL UNIQUE,
    outlet_id           UUID NOT NULL REFERENCES outlets(id) ON DELETE RESTRICT,
    supplier_id         UUID NOT NULL REFERENCES suppliers(id) ON DELETE RESTRICT,
    status              VARCHAR(24) NOT NULL DEFAULT 'draft'
                        CHECK (status IN ('draft', 'ordered', 'received', 'cancelled')),
    total_cost          NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total_cost >= 0),
    notes               TEXT,
    ordered_at          TIMESTAMPTZ,
    received_at         TIMESTAMPTZ,
    created_by_staff_id UUID REFERENCES staff(id) ON DELETE SET NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_po_outlet_status ON purchase_orders(outlet_id, status);
CREATE INDEX idx_po_supplier_id ON purchase_orders(supplier_id);

CREATE TABLE purchase_order_items (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    purchase_order_id   UUID NOT NULL REFERENCES purchase_orders(id) ON DELETE CASCADE,
    inventory_item_id   UUID NOT NULL REFERENCES inventory_items(id) ON DELETE RESTRICT,
    qty_ordered         NUMERIC(14,3) NOT NULL CHECK (qty_ordered > 0),
    unit_cost           NUMERIC(12,4) NOT NULL CHECK (unit_cost >= 0),
    line_total          NUMERIC(12,2) NOT NULL CHECK (line_total >= 0)
);

CREATE INDEX idx_po_items_po_id ON purchase_order_items(purchase_order_id);
CREATE INDEX idx_po_items_inv_id ON purchase_order_items(inventory_item_id);

-- Inter-outlet stock transfers
CREATE TABLE stock_transfers (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    transfer_number     VARCHAR(40) NOT NULL UNIQUE,
    from_outlet_id      UUID NOT NULL REFERENCES outlets(id) ON DELETE RESTRICT,
    to_outlet_id        UUID NOT NULL REFERENCES outlets(id) ON DELETE RESTRICT,
    status              VARCHAR(24) NOT NULL DEFAULT 'draft'
                        CHECK (status IN ('draft', 'in_transit', 'received', 'cancelled')),
    notes               TEXT,
    shipped_at          TIMESTAMPTZ,
    received_at         TIMESTAMPTZ,
    created_by_staff_id UUID REFERENCES staff(id) ON DELETE SET NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (from_outlet_id <> to_outlet_id)
);

CREATE INDEX idx_transfers_from_outlet ON stock_transfers(from_outlet_id, status);
CREATE INDEX idx_transfers_to_outlet ON stock_transfers(to_outlet_id, status);

CREATE TABLE stock_transfer_items (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    stock_transfer_id   UUID NOT NULL REFERENCES stock_transfers(id) ON DELETE CASCADE,
    inventory_item_id   UUID NOT NULL REFERENCES inventory_items(id) ON DELETE RESTRICT,
    qty                 NUMERIC(14,3) NOT NULL CHECK (qty > 0)
);

CREATE INDEX idx_transfer_items_transfer_id ON stock_transfer_items(stock_transfer_id);
CREATE INDEX idx_transfer_items_inv_id ON stock_transfer_items(inventory_item_id);

-- Dining tables (ready for future table QR dine-in ordering)
CREATE TABLE dining_tables (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id       UUID NOT NULL REFERENCES outlets(id) ON DELETE CASCADE,
    table_code      VARCHAR(24) NOT NULL,
    capacity        INTEGER NOT NULL CHECK (capacity > 0),
    status          VARCHAR(16) NOT NULL DEFAULT 'available'
                    CHECK (status IN ('available', 'occupied', 'reserved', 'cleaning')),
    qr_token        VARCHAR(64) UNIQUE,
    is_active       BOOLEAN NOT NULL DEFAULT true,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (outlet_id, table_code)
);

CREATE INDEX idx_dining_tables_outlet_status ON dining_tables(outlet_id, status);

-- Table reservations
CREATE TABLE reservations (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id           UUID NOT NULL REFERENCES outlets(id) ON DELETE CASCADE,
    customer_id         UUID REFERENCES customers(id) ON DELETE SET NULL,
    dining_table_id     UUID REFERENCES dining_tables(id) ON DELETE SET NULL,
    guest_name          VARCHAR(120) NOT NULL,
    guest_phone         VARCHAR(32),
    party_size          INTEGER NOT NULL CHECK (party_size > 0),
    reserved_for        TIMESTAMPTZ NOT NULL,
    status              VARCHAR(16) NOT NULL DEFAULT 'pending'
                        CHECK (status IN ('pending', 'confirmed', 'seated', 'cancelled', 'no_show')),
    notes               TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_reservations_outlet_time ON reservations(outlet_id, reserved_for);
CREATE INDEX idx_reservations_customer_id ON reservations(customer_id);
