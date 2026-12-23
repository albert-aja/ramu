-- ==============================================================================
-- Ramu — Supabase Row Level Security (RLS) & Realtime Publication
-- Run AFTER Flyway migrations V1..V3.
--
-- Security Model:
--   1. RLS is enabled on ALL public tables (no FORCE ROW LEVEL SECURITY so the
--      Java backend's privileged DB role performs controlled transactional writes).
--   2. ZERO INSERT / UPDATE / DELETE policies exist for anon or authenticated.
--      All business writes MUST go through the Java Spring Boot API.
--   3. Read-only SELECT policies expose ONLY safe catalog tables publicly and
--      safe order_status_events projections for Supabase Realtime (KDS & pickup).
--   4. auth.uid() is always wrapped in (select auth.uid()) per Supabase perf best practices.
-- ==============================================================================

-- Private schema for helper functions (not exposed via PostgREST)
CREATE SCHEMA IF NOT EXISTS private;
REVOKE ALL ON SCHEMA private FROM PUBLIC;
GRANT USAGE ON SCHEMA private TO authenticated;

CREATE OR REPLACE FUNCTION private.is_staff_for_outlet(target_outlet_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.staff s
    WHERE s.auth_user_id = (SELECT auth.uid())
      AND s.is_active = true
      AND (s.outlet_id = target_outlet_id OR s.outlet_id IS NULL)
  );
$$;

REVOKE EXECUTE ON FUNCTION private.is_staff_for_outlet(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.is_staff_for_outlet(uuid) TO authenticated;

-- ------------------------------------------------------------------------------
-- Enable RLS on ALL public business tables
-- ------------------------------------------------------------------------------
ALTER TABLE public.outlets                   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.staff                     ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.staff_shifts              ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customers                 ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loyalty_ledger            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.rewards                   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customer_coupons          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promos                    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.menu_categories           ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.menu_items                ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.modifier_options          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.menu_item_modifier_links  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.outlet_menu_availability  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.outlet_menu_daily_stock   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory_items           ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.outlet_inventory          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipe_items              ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory_movements       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.suppliers                 ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.purchase_orders           ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.purchase_order_items      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stock_transfers           ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stock_transfer_items      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dining_tables             ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reservations              ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.outlet_ticket_sequences   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cash_sessions             ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders                    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items               ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_item_modifiers      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments                  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.idempotency_records       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.finance_ledger            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs                ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_status_events       ENABLE ROW LEVEL SECURITY;

-- ------------------------------------------------------------------------------
-- Public read-only catalog policies (anon + authenticated)
-- ------------------------------------------------------------------------------
DROP POLICY IF EXISTS outlets_public_read ON public.outlets;
CREATE POLICY outlets_public_read ON public.outlets
  FOR SELECT TO anon, authenticated
  USING (is_active = true);

DROP POLICY IF EXISTS menu_categories_public_read ON public.menu_categories;
CREATE POLICY menu_categories_public_read ON public.menu_categories
  FOR SELECT TO anon, authenticated
  USING (is_active = true);

DROP POLICY IF EXISTS menu_items_public_read ON public.menu_items;
CREATE POLICY menu_items_public_read ON public.menu_items
  FOR SELECT TO anon, authenticated
  USING (is_active = true);

DROP POLICY IF EXISTS modifier_options_public_read ON public.modifier_options;
CREATE POLICY modifier_options_public_read ON public.modifier_options
  FOR SELECT TO anon, authenticated
  USING (is_active = true);

DROP POLICY IF EXISTS menu_item_modifier_links_public_read ON public.menu_item_modifier_links;
CREATE POLICY menu_item_modifier_links_public_read ON public.menu_item_modifier_links
  FOR SELECT TO anon, authenticated
  USING (true);

DROP POLICY IF EXISTS outlet_menu_availability_public_read ON public.outlet_menu_availability;
CREATE POLICY outlet_menu_availability_public_read ON public.outlet_menu_availability
  FOR SELECT TO anon, authenticated
  USING (true);

DROP POLICY IF EXISTS promos_public_read ON public.promos;
CREATE POLICY promos_public_read ON public.promos
  FOR SELECT TO anon, authenticated
  USING (
    is_active = true
    AND now() >= starts_at
    AND (ends_at IS NULL OR now() <= ends_at)
  );

DROP POLICY IF EXISTS rewards_public_read ON public.rewards;
CREATE POLICY rewards_public_read ON public.rewards
  FOR SELECT TO anon, authenticated
  USING (is_active = true);

-- ------------------------------------------------------------------------------
-- Scoped Realtime status projection (NO financial fields in this table)
-- Customers see only their own order events; active staff see their outlet events.
-- ------------------------------------------------------------------------------
DROP POLICY IF EXISTS order_status_events_scoped_read ON public.order_status_events;
CREATE POLICY order_status_events_scoped_read ON public.order_status_events
  FOR SELECT TO authenticated
  USING (
    customer_auth_user_id = (SELECT auth.uid())
    OR (SELECT private.is_staff_for_outlet(outlet_id))
  );

-- ------------------------------------------------------------------------------
-- Register safe status projection table in Supabase Realtime publication
-- ------------------------------------------------------------------------------
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    IF NOT EXISTS (
      SELECT 1
      FROM pg_publication_tables
      WHERE pubname = 'supabase_realtime'
        AND schemaname = 'public'
        AND tablename = 'order_status_events'
    ) THEN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.order_status_events;
    END IF;
  END IF;
END $$;
