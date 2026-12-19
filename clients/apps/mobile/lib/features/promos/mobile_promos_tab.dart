import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/mobile_l10n_helpers.dart';
import '../mobile_providers.dart';

class MobilePromosTab extends ConsumerWidget {
  const MobilePromosTab({required this.outletId, super.key});

  final String outletId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = RamuLocalizations.of(context);
    final promosAsync = ref.watch(mobilePromosProvider(outletId));

    return promosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.errorGeneric(e.toString())),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => ref.invalidate(mobilePromosProvider(outletId)),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
      data: (promos) {
        if (promos.isEmpty) {
          return RamuMascotEmptyState(
            pose: RamuMascotPose.promoMegaphone,
            message: l10n.promosEmpty,
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(mobilePromosProvider(outletId));
            await ref.read(mobilePromosProvider(outletId).future);
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: promos.length,
            itemBuilder: (context, idx) {
              final promo = promos[idx];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (promo.imageStoragePath != null &&
                        promo.imageStoragePath!.trim().isNotEmpty)
                      RamuStorageImage(
                        storagePath: promo.imageStoragePath,
                        defaultBucket: RamuStorageBuckets.promoBanners,
                        width: double.infinity,
                        height: 120,
                        borderRadius: BorderRadius.zero,
                        fallbackIcon: Icons.campaign_outlined,
                        fallbackIconSize: 36,
                        semanticLabel: promo.title,
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(
                                  promo.isGlobal
                                      ? l10n.promoGlobalBadge
                                      : l10n.promoOutletBadge,
                                ),
                              ),
                              if (promo.endsAt != null)
                                Text(
                                  l10n.promoValidUntil(
                                    formatShortDate(promo.endsAt!),
                                  ),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            promo.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(promo.body),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
