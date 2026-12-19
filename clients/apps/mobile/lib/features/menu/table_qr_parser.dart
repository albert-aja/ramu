const List<String> _tokenQueryKeys = <String>[
  'token',
  'qrToken',
  'qr',
  'tableQr',
];

/// Extracts a Table QR token from a raw token string, web URL, or deep link.
///
/// Supported formats:
/// - Raw token: `jkt-scbd-t01`
/// - Query parameter URL: `https://ramu.cafe/order?token=jkt-scbd-t01`
/// - Path URL or deep link: `https://ramu.cafe/table/jkt-scbd-t01` or
///   `ramu://table/jkt-scbd-t01`
String? extractTableQrToken(String? rawValue) {
  final trimmed = rawValue?.trim() ?? '';
  if (trimmed.isEmpty) {
    return null;
  }

  final uri = Uri.tryParse(trimmed);
  if (uri != null && (uri.hasScheme || uri.host.isNotEmpty)) {
    for (final key in _tokenQueryKeys) {
      final candidate = uri.queryParameters[key]?.trim();
      if (candidate != null && candidate.isNotEmpty) {
        return candidate;
      }
    }
    final segments = uri.pathSegments
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (segments.isNotEmpty) {
      return segments.last;
    }
    return null;
  }

  return trimmed;
}
