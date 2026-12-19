import 'package:flutter_test/flutter_test.dart';
import 'package:ramu_core/ramu_core.dart';

void main() {
  group('resolveSupabasePublicImageUrl', () {
    test('resolves known bucket paths and strips trailing slash on base URL',
        () {
      expect(
        resolveSupabasePublicImageUrl(
          supabaseUrl: 'https://demo.supabase.co/',
          storagePath: 'menu-images/iced-oat-latte.jpg',
          defaultBucket: RamuStorageBuckets.menuImages,
        ),
        'https://demo.supabase.co/storage/v1/object/public/menu-images/iced-oat-latte.jpg',
      );
      expect(
        resolveSupabasePublicImageUrl(
          supabaseUrl: 'https://demo.supabase.co',
          storagePath: 'promo-banners/launch.jpg',
          defaultBucket: RamuStorageBuckets.promoBanners,
        ),
        'https://demo.supabase.co/storage/v1/object/public/promo-banners/launch.jpg',
      );
      expect(
        resolveSupabasePublicImageUrl(
          supabaseUrl: 'https://demo.supabase.co',
          storagePath: 'merch-images/tote.jpg',
          defaultBucket: RamuStorageBuckets.merchImages,
        ),
        'https://demo.supabase.co/storage/v1/object/public/merch-images/tote.jpg',
      );
    });

    test('preserves explicit bucket prefix even when different from default',
        () {
      expect(
        resolveSupabasePublicImageUrl(
          supabaseUrl: 'https://demo.supabase.co',
          storagePath: '/merch-images/house-blend-250.jpg',
          defaultBucket: RamuStorageBuckets.menuImages,
        ),
        'https://demo.supabase.co/storage/v1/object/public/merch-images/house-blend-250.jpg',
      );
    });

    test('prepends defaultBucket for bare paths and encodes segments', () {
      expect(
        resolveSupabasePublicImageUrl(
          supabaseUrl: 'https://demo.supabase.co',
          storagePath: 'seasonal/winter latte.jpg',
          defaultBucket: RamuStorageBuckets.menuImages,
        ),
        'https://demo.supabase.co/storage/v1/object/public/menu-images/seasonal/winter%20latte.jpg',
      );
    });

    test('passes through valid absolute http/https URLs', () {
      expect(
        resolveSupabasePublicImageUrl(
          supabaseUrl: '',
          storagePath: 'https://cdn.example.com/ramu/latte.webp',
          defaultBucket: RamuStorageBuckets.menuImages,
        ),
        'https://cdn.example.com/ramu/latte.webp',
      );
      expect(
        resolveSupabasePublicImageUrl(
          supabaseUrl: 'https://demo.supabase.co',
          storagePath: 'https://',
          defaultBucket: RamuStorageBuckets.menuImages,
        ),
        isNull,
      );
    });

    test('returns null for blank path, bucket-only path, or empty base URL',
        () {
      expect(
        resolveSupabasePublicImageUrl(
          supabaseUrl: 'https://demo.supabase.co',
          storagePath: null,
          defaultBucket: RamuStorageBuckets.menuImages,
        ),
        isNull,
      );
      expect(
        resolveSupabasePublicImageUrl(
          supabaseUrl: 'https://demo.supabase.co',
          storagePath: '   ',
          defaultBucket: RamuStorageBuckets.menuImages,
        ),
        isNull,
      );
      expect(
        resolveSupabasePublicImageUrl(
          supabaseUrl: 'https://demo.supabase.co',
          storagePath: 'menu-images/',
          defaultBucket: RamuStorageBuckets.menuImages,
        ),
        isNull,
      );
      expect(
        resolveSupabasePublicImageUrl(
          supabaseUrl: '',
          storagePath: 'menu-images/iced-oat-latte.jpg',
          defaultBucket: RamuStorageBuckets.menuImages,
        ),
        isNull,
      );
    });
  });
}
