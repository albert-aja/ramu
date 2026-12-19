-- ==============================================================================
-- Ramu — Supabase Storage Buckets & Policies
-- Buckets: menu-images, promo-banners, merch-images
-- Read: public (CDN display in Customer/POS/Admin apps)
-- Write/Delete: service_role only (uploads go through Java backend or back-office service)
-- ==============================================================================

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  ('menu-images',   'menu-images',   true, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('promo-banners', 'promo-banners', true, 10485760, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('merch-images',  'merch-images',  true, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp'])
ON CONFLICT (id) DO UPDATE
SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

-- Public read policies for Ramu asset buckets
DROP POLICY IF EXISTS ramu_storage_public_read ON storage.objects;
CREATE POLICY ramu_storage_public_read
  ON storage.objects
  FOR SELECT
  TO anon, authenticated
  USING (bucket_id IN ('menu-images', 'promo-banners', 'merch-images'));

-- Restrict inserts/updates/deletes strictly to service_role
DROP POLICY IF EXISTS ramu_storage_service_write ON storage.objects;
CREATE POLICY ramu_storage_service_write
  ON storage.objects
  FOR ALL
  TO service_role
  USING (bucket_id IN ('menu-images', 'promo-banners', 'merch-images'))
  WITH CHECK (bucket_id IN ('menu-images', 'promo-banners', 'merch-images'));
