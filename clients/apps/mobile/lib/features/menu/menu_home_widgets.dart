import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../mobile_providers.dart';

/// Cream hero block: where you are ordering, the headline and the search box.
class MenuHeader extends StatelessWidget {
  const MenuHeader({
    required this.outlet,
    required this.tableQr,
    required this.onChangeOutlet,
    required this.onLeaveTable,
    required this.onSearch,
    super.key,
  });

  final OutletDto outlet;
  final TableQrContextDto? tableQr;
  final VoidCallback onChangeOutlet;
  final VoidCallback onLeaveTable;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final theme = Theme.of(context);
    final onColor = theme.colorScheme.onSurface;
    final soft = theme.colorScheme.onSurfaceVariant;
    final table = tableQr;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 4, 12, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (table != null)
                const RamuMascot(
                  pose: RamuMascotPose.hostTableQr,
                  size: 40,
                  borderRadius: 12,
                )
              else
                Icon(Icons.location_on, color: theme.colorScheme.tertiary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      table != null
                          ? l10n.tableQrActiveBanner(
                              table.table.tableCode,
                              table.outlet.name,
                            )
                          : outlet.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: onColor,
                      ),
                    ),
                    if (table != null || outlet.address != null)
                      Text(
                        table != null ? l10n.tableQrGuestNote : outlet.address!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: soft),
                      ),
                  ],
                ),
              ),
              TextButton(
                onPressed: table != null ? onLeaveTable : onChangeOutlet,
                child: Text(
                  table != null ? l10n.tableQrLeave : l10n.chooseOutlet,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.homeHeadline,
            style: theme.textTheme.headlineSmall?.copyWith(color: onColor),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextField(
              onChanged: onSearch,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.menuSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Latest promo and, for signed-in customers, their points.
class MenuHighlights extends ConsumerWidget {
  const MenuHighlights({
    required this.outletId,
    required this.onOpenPromos,
    required this.onOpenRewards,
    super.key,
  });

  final String outletId;
  final VoidCallback onOpenPromos;
  final VoidCallback onOpenRewards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = RamuLocalizations.of(context);
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider);
    final isCustomer = auth.isAuthenticated && auth.profile!.isCustomer;
    // Highlights are optional: while loading or on error, show nothing.
    final promos = ref.watch(mobilePromosProvider(outletId)).valueOrNull;
    final points = isCustomer
        ? ref.watch(customerLoyaltyProvider).valueOrNull?.pointsBalance
        : null;
    final promo = (promos == null || promos.isEmpty) ? null : promos.first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (promo != null)
            Card(
              margin: EdgeInsets.zero,
              color: theme.colorScheme.primaryContainer,
              child: InkWell(
                onTap: onOpenPromos,
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              promo.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              promo.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    RamuStorageImage(
                      storagePath: promo.imageStoragePath,
                      defaultBucket: RamuStorageBuckets.promoBanners,
                      width: 108,
                      height: 104,
                      borderRadius: BorderRadius.zero,
                      fallbackIcon: Icons.local_offer_outlined,
                      semanticLabel: promo.title,
                    ),
                  ],
                ),
              ),
            ),
          if (points != null) ...[
            const SizedBox(height: 10),
            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                onTap: onOpenRewards,
                leading: Icon(
                  Icons.stars_rounded,
                  color: theme.colorScheme.tertiary,
                ),
                title: Text(l10n.pointsUnit(points)),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CategoryBar extends StatelessWidget {
  const CategoryBar({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    super.key,
  });

  final List<MenuCategoryDto> categories;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    Widget chip(String label, String? id) {
      final selected = selectedId == id;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          selectedColor: scheme.primary,
          labelStyle: TextStyle(
            color: selected ? scheme.onPrimary : scheme.onSurface,
          ),
          shape: const StadiumBorder(),
          onSelected: (_) => onSelected(id),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          chip(l10n.allCategories, null),
          for (final c in categories) chip(c.name, c.id),
        ],
      ),
    );
  }
}

/// Photo-first product card; sold out items are dimmed and cannot be tapped.
class MenuItemCard extends StatelessWidget {
  const MenuItemCard({
    required this.item,
    required this.currency,
    required this.onTap,
    super.key,
  });

  static const double _photoHeight = 120;

  /// Leaves room for larger system text sizes.
  static double heightFor(BuildContext context) =>
      _photoHeight + MediaQuery.textScalerOf(context).scale(132);

  final MenuItemDto item;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final disabled = !item.canOrder;
    final small = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    String money(double value) =>
        CurrencyFormatter.formatMoney(value, currency);

    return Card(
      margin: EdgeInsets.zero,
      color: disabled ? scheme.surfaceContainerHighest : null,
      child: InkWell(
        onTap: disabled ? null : onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: _photoHeight,
              child: disabled
                  ? const Center(
                      child: RamuMascot(
                        pose: RamuMascotPose.kitchenSoldOut,
                        size: 84,
                        borderRadius: 16,
                      ),
                    )
                  : RamuStorageImage(
                      storagePath: item.imageStoragePath,
                      defaultBucket: RamuStorageBuckets.menuImages,
                      width: double.infinity,
                      height: _photoHeight,
                      borderRadius: BorderRadius.zero,
                      fallbackIcon: Icons.restaurant_menu,
                      fallbackIconSize: 36,
                      semanticLabel: item.name,
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: disabled ? scheme.onSurfaceVariant : null,
                      ),
                    ),
                    if (disabled)
                      Text(
                        item.isAvailable ? l10n.soldOutToday : l10n.soldOut86,
                        style: small?.copyWith(
                          color: scheme.error,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    else if (item.portionsLeft != null)
                      Text(
                        l10n.portionsLeftToday(item.portionsLeft!),
                        style: small,
                      )
                    else if (item.description?.isNotEmpty ?? false)
                      Text(
                        item.description!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: small,
                      ),
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (item.hasPriceOverride)
                                Text(
                                  money(item.basePrice),
                                  style: small?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              Text(
                                money(item.effectivePrice),
                                style: theme.textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ),
                        if (!disabled)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.add,
                              size: 20,
                              color: scheme.onPrimary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating summary of the cart, shown once something is in it.
class CartBar extends StatelessWidget {
  const CartBar({
    required this.count,
    required this.total,
    required this.onOpen,
    super.key,
  });

  final int count;
  final String total;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Material(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(RamuTheme.radius),
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(RamuTheme.radius),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w600,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.shopping_bag_outlined, color: scheme.onPrimary),
                  const SizedBox(width: 10),
                  Text(l10n.viewCart),
                  const Spacer(),
                  Text('${l10n.cartItemCount(count)} · $total'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
