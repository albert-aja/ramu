import 'package:flutter/material.dart';

/// Semantic mascot poses backed by bundled assets inside `ramu_core`.
///
/// Generated poses (`01`–`09`, `11`) map directly to their own artwork;
/// remaining catalog poses (`10`, `12`–`24`) alias to the closest existing
/// asset until image-generation quota resets.
enum RamuMascotPose {
  baristaWelcome('assets/mascots/01_calico_barista_welcome.jpg'),
  cashierSuccess('assets/mascots/02_ginger_tabby_cashier_success.jpg'),
  managerFinance('assets/mascots/03_tuxedo_manager_finance.jpg'),
  kitchenSoldOut('assets/mascots/04_siamese_kitchen_soldout.jpg'),
  inventoryAlert('assets/mascots/05_gray_tabby_inventory_alert.jpg'),
  rewardsCelebrate('assets/mascots/06_tortie_rewards_celebrate.jpg'),
  ensembleCrew('assets/mascots/07_ensemble_cat_crew_banner.jpg'),
  kdsReady('assets/mascots/08_calico_barista_kds_ready.jpg'),
  hostTableQr('assets/mascots/09_ginger_tabby_host_table_qr.jpg'),
  managerPinLock('assets/mascots/11_tuxedo_manager_pin_lock.jpg'),
  // Aliased extended catalog poses (10, 12–24 pending image quota reset).
  kitchenPreparing('assets/mascots/08_calico_barista_kds_ready.jpg'),
  deliveryTransfer('assets/mascots/05_gray_tabby_inventory_alert.jpg'),
  kdsIdleCaughtUp('assets/mascots/01_calico_barista_welcome.jpg'),
  cartEmpty('assets/mascots/01_calico_barista_welcome.jpg'),
  promoMegaphone('assets/mascots/06_tortie_rewards_celebrate.jpg'),
  hostReserved('assets/mascots/09_ginger_tabby_host_table_qr.jpg'),
  auditorScroll('assets/mascots/03_tuxedo_manager_finance.jpg'),
  techPolling('assets/mascots/05_gray_tabby_inventory_alert.jpg'),
  modifierOatMilk('assets/mascots/01_calico_barista_welcome.jpg'),
  qrCameraFallback('assets/mascots/09_ginger_tabby_host_table_qr.jpg'),
  rewardsKeepBrewing('assets/mascots/06_tortie_rewards_celebrate.jpg'),
  inventoryPoReceived('assets/mascots/05_gray_tabby_inventory_alert.jpg'),
  confusedError('assets/mascots/01_calico_barista_welcome.jpg'),
  managerVoidStamp('assets/mascots/03_tuxedo_manager_finance.jpg');

  const RamuMascotPose(this.assetPath);

  final String assetPath;
}

/// Framed square Ramu cat mascot illustration loaded from `ramu_core`.
class RamuMascot extends StatelessWidget {
  const RamuMascot({
    required this.pose,
    this.size = 96,
    this.borderRadius = 16,
    this.semanticLabel,
    this.showBorder = true,
    super.key,
  });

  static const Color creamBackdrop = Color(0xFFF6F3EB);

  final RamuMascotPose pose;
  final double size;
  final double borderRadius;
  final String? semanticLabel;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: creamBackdrop,
        borderRadius: radius,
        border: showBorder
            ? Border.all(
                color: Theme.of(context)
                    .colorScheme
                    .outlineVariant
                    .withValues(alpha: 0.6),
              )
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Image.asset(
          pose.assetPath,
          package: 'ramu_core',
          width: size,
          height: size,
          fit: BoxFit.cover,
          excludeFromSemantics: semanticLabel == null,
          semanticLabel: semanticLabel,
          errorBuilder: (_, __, ___) => Center(
            child: Icon(
              Icons.pets,
              size: size * 0.45,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Scroll-safe centered empty state pairing a [RamuMascot] with localized copy.
class RamuMascotEmptyState extends StatelessWidget {
  const RamuMascotEmptyState({
    required this.pose,
    required this.message,
    this.mascotSize = 104,
    this.subtitle,
    this.action,
    super.key,
  });

  final RamuMascotPose pose;
  final String message;
  final double mascotSize;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RamuMascot(pose: pose, size: mascotSize),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 12),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
