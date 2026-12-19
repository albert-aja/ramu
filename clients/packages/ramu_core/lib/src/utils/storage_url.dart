/// Public Supabase Storage bucket names used by Ramu client apps.
abstract final class RamuStorageBuckets {
  static const String menuImages = 'menu-images';
  static const String promoBanners = 'promo-banners';
  static const String merchImages = 'merch-images';

  static const Set<String> publicBuckets = <String>{
    menuImages,
    promoBanners,
    merchImages,
  };
}

/// Resolves a stored bucket/object path into a public Supabase Storage URL.
///
/// Returns `null` when [storagePath] is blank or when [supabaseUrl] is empty
/// (except for absolute `http`/`https` URLs, which pass through unchanged).
/// When [storagePath] already starts with a known bucket name (for example
/// `merch-images/house-blend-250.jpg`), that bucket is preserved instead of
/// prefixing [defaultBucket].
String? resolveSupabasePublicImageUrl({
  required String supabaseUrl,
  required String? storagePath,
  required String defaultBucket,
}) {
  final trimmedPath = storagePath?.trim() ?? '';
  if (trimmedPath.isEmpty) {
    return null;
  }

  if (trimmedPath.startsWith('http://') || trimmedPath.startsWith('https://')) {
    final parsed = Uri.tryParse(trimmedPath);
    if (parsed != null && parsed.host.isNotEmpty) {
      return trimmedPath;
    }
    return null;
  }

  final base = supabaseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
  if (base.isEmpty) {
    return null;
  }

  final strippedPath = trimmedPath.replaceFirst(RegExp(r'^/+'), '');
  final segments = strippedPath
      .split('/')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (segments.isEmpty) {
    return null;
  }

  final String bucket;
  final List<String> objectSegments;
  if (RamuStorageBuckets.publicBuckets.contains(segments.first)) {
    bucket = segments.first;
    objectSegments = segments.sublist(1);
  } else {
    bucket = defaultBucket;
    objectSegments = segments;
  }

  if (objectSegments.isEmpty) {
    return null;
  }

  final encodedPath = objectSegments.map(Uri.encodeComponent).join('/');
  return '$base/storage/v1/object/public/$bucket/$encodedPath';
}
