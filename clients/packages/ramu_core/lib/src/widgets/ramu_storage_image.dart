import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/core_providers.dart';
import '../utils/storage_url.dart';

typedef RamuNetworkImageBuilder = Widget Function(
  BuildContext context,
  String imageUrl,
  BoxFit fit,
  Widget placeholder,
  Widget errorWidget,
);

/// Optional override for intercepting image URLs in widget tests.
final ramuNetworkImageBuilderProvider = Provider<RamuNetworkImageBuilder?>(
  (ref) => null,
);

/// Renders a public Supabase Storage asset via [CachedNetworkImage] with a
/// static placeholder and graceful fallback icon when unconfigured or offline.
class RamuStorageImage extends ConsumerWidget {
  const RamuStorageImage({
    required this.storagePath,
    required this.defaultBucket,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.local_cafe_outlined,
    this.fallbackIconSize = 28,
    this.dimmed = false,
    this.semanticLabel,
    super.key,
  });

  final String? storagePath;
  final String defaultBucket;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final BoxFit fit;
  final IconData fallbackIcon;
  final double fallbackIconSize;
  final bool dimmed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(ramuEnvProvider);
    final customBuilder = ref.watch(ramuNetworkImageBuilderProvider);
    final colorScheme = Theme.of(context).colorScheme;

    final resolvedUrl = resolveSupabasePublicImageUrl(
      supabaseUrl: env.supabaseUrl,
      storagePath: storagePath,
      defaultBucket: defaultBucket,
    );

    final fallbackBox = ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          fallbackIcon,
          size: fallbackIconSize,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );

    final Widget content;
    if (resolvedUrl == null) {
      content = fallbackBox;
    } else if (customBuilder != null) {
      content = customBuilder(
        context,
        resolvedUrl,
        fit,
        fallbackBox,
        fallbackBox,
      );
    } else {
      content = CachedNetworkImage(
        imageUrl: resolvedUrl,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 180),
        placeholder: (BuildContext context, String url) => fallbackBox,
        errorWidget: (BuildContext context, String url, Object error) =>
            fallbackBox,
      );
    }

    final clipped = ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: dimmed ? Opacity(opacity: 0.45, child: content) : content,
      ),
    );

    return Semantics(
      label: semanticLabel,
      image: true,
      child: clipped,
    );
  }
}
