import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../auth/customer_auth_sheet.dart';
import '../mobile_providers.dart';

class MobileCartCheckoutSheet extends ConsumerStatefulWidget {
  const MobileCartCheckoutSheet({
    required this.outlet,
    super.key,
  });

  final OutletDto outlet;

  @override
  ConsumerState<MobileCartCheckoutSheet> createState() =>
      _MobileCartCheckoutSheetState();
}

class _MobileCartCheckoutSheetState
    extends ConsumerState<MobileCartCheckoutSheet> {
  late final TextEditingController _couponController;
  late final TextEditingController _notesController;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final cart = ref.read(mobileCartProvider);
    _couponController = TextEditingController(text: cart.couponCode);
    _notesController = TextEditingController(text: cart.orderNotes);
  }

  @override
  void dispose() {
    _couponController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final tableQr = ref.read(activeTableQrProvider);
    final auth = ref.read(authControllerProvider);

    if (tableQr == null && (!auth.isAuthenticated || !auth.profile!.isCustomer)) {
      final ok = await showCustomerAuthSheet(context);
      if (!ok || !mounted) return;
      if (!ref.read(authControllerProvider).profile!.isCustomer) {
        setState(() => _error = RamuLocalizations.of(context).customerOnlyWarning);
        return;
      }
    }

    final cart = ref.read(mobileCartProvider);
    if (cart.lines.isEmpty || _submitting) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final linePayloads = cart.lines
          .map(
            (line) => OrderLinePayload(
              menuItemId: line.menuItem.id,
              qty: line.qty,
              modifierOptionIds: line.modifiers.map((m) => m.id).toList(),
              notes: line.notes,
            ),
          )
          .toList();

      final OrderDetailDto detail;
      if (tableQr != null && tableQr.table.qrToken != null) {
        detail = await ref.read(ramuApiClientProvider).createTableQrOrder(
              tableQr.table.qrToken!,
              TableQrOrderPayload(
                items: linePayloads,
                couponCode: _couponController.text.trim(),
                notes: _notesController.text.trim(),
              ),
              idempotencyKey: IdempotencyKey.generate(),
            );
      } else {
        final payload = CreateOrderPayload(
          outletId: widget.outlet.id,
          channel: OrderChannel.mobileApp,
          fulfillmentType: cart.fulfillmentType,
          diningTableId: cart.fulfillmentType == FulfillmentType.dineIn
              ? cart.diningTableId
              : null,
          couponCode: _couponController.text.trim(),
          notes: _notesController.text.trim(),
          items: linePayloads,
        );
        detail = await ref.read(ramuApiClientProvider).createCustomerOrder(
              payload,
              idempotencyKey: IdempotencyKey.generate(),
            );
      }

      ref.read(mobileCartProvider.notifier).clear();
      if (tableQr != null) {
        ref.read(mobileCartProvider.notifier).setFulfillmentType(FulfillmentType.dineIn);
        ref.read(mobileCartProvider.notifier).setDiningTable(tableQr.table.id);
      }
      ref.invalidate(customerOrdersProvider);
      ref.invalidate(customerLoyaltyProvider);
      ref.invalidate(mobileOutletMenuProvider(widget.outlet.id));

      if (!mounted) return;
      setState(() => _submitting = false);
      Navigator.of(context).pop(detail);
    } catch (e) {
      if (!mounted) return;
      final soldOut = e is RamuApiException && e.code == 'DAILY_LIMIT_REACHED';
      if (soldOut) ref.invalidate(mobileOutletMenuProvider(widget.outlet.id));
      setState(() {
        _error = soldOut ? RamuLocalizations.of(context).dailyLimitReachedError : e.toString();
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final cart = ref.watch(mobileCartProvider);
    final cartNotifier = ref.read(mobileCartProvider.notifier);
    final tables =
        ref.watch(mobileOutletTablesProvider(widget.outlet.id)).valueOrNull ??
            const <DiningTableDto>[];
    final auth = ref.watch(authControllerProvider);
    final availableCoupons = auth.isAuthenticated && auth.profile!.isCustomer
        ? (ref.watch(customerLoyaltyProvider).valueOrNull?.coupons ??
                const <CustomerCouponDto>[])
            .where((c) => c.isAvailable)
            .toList()
        : const <CustomerCouponDto>[];

    final selectedCouponValue = availableCoupons.any(
      (c) => c.code == _couponController.text.trim().toUpperCase(),
    )
        ? _couponController.text.trim().toUpperCase()
        : null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  l10n.checkoutTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                if (cart.lines.isNotEmpty)
                  TextButton(
                    onPressed: cartNotifier.clear,
                    child: Text(l10n.clearCart),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (ref.watch(activeTableQrProvider) case final tableQr?)
              Chip(
                avatar: const Icon(Icons.qr_code_2, size: 18),
                label: Text(
                  l10n.tableQrActiveBanner(
                    tableQr.table.tableCode,
                    tableQr.outlet.name,
                  ),
                ),
              )
            else ...[
              SegmentedButton<FulfillmentType>(
                segments: [
                  ButtonSegment(
                    value: FulfillmentType.pickup,
                    label: Text(l10n.pickup),
                  ),
                  ButtonSegment(
                    value: FulfillmentType.dineIn,
                    label: Text(l10n.dineIn),
                  ),
                ],
                selected: <FulfillmentType>{cart.fulfillmentType},
                onSelectionChanged: (sel) =>
                    cartNotifier.setFulfillmentType(sel.first),
              ),
              if (cart.fulfillmentType == FulfillmentType.dineIn) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: cart.diningTableId,
                  decoration: InputDecoration(
                    labelText: l10n.selectTable,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(
                        l10n.noTableSelected,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final t in tables)
                      DropdownMenuItem<String?>(
                        value: t.id,
                        child: Text(
                          l10n.tableOptionLabel(t.tableCode, t.capacity),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: cartNotifier.setDiningTable,
                ),
              ],
            ],
            const SizedBox(height: 12),
            if (cart.lines.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: RamuMascotEmptyState(
                  pose: RamuMascotPose.cartEmpty,
                  message: l10n.cartEmpty,
                  mascotSize: 88,
                ),
              )
            else
              for (var i = 0; i < cart.lines.length; i++) ...[
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(cart.lines[i].menuItem.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (cart.lines[i].modifiers.isNotEmpty)
                        Text(
                          cart.lines[i].modifiers.map((m) => m.name).join(', '),
                        ),
                      Text(
                        CurrencyFormatter.formatMoney(
                          cart.lines[i].estimatedLineTotal,
                          widget.outlet.currencyCode,
                        ),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => cartNotifier.decrementQty(i),
                      ),
                      Text('${cart.lines[i].qty}'),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => cartNotifier.incrementQty(i),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 6),
              ],
            if (availableCoupons.isNotEmpty) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: selectedCouponValue,
                decoration: InputDecoration(
                  labelText: l10n.selectCoupon,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(
                      l10n.noCouponApplied,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  for (final c in availableCoupons)
                    DropdownMenuItem<String?>(
                      value: c.code,
                      child: Text(
                        c.code,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (val) {
                  setState(() {
                    _couponController.text = val ?? '';
                  });
                  cartNotifier.setCouponCode(val ?? '');
                },
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: _couponController,
              onChanged: cartNotifier.setCouponCode,
              decoration: InputDecoration(
                labelText: l10n.couponCodeLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notesController,
              onChanged: cartNotifier.setOrderNotes,
              decoration: InputDecoration(
                labelText: l10n.orderNotesLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.estimatedSubtotal,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  CurrencyFormatter.formatMoney(
                    cart.estimatedSubtotal,
                    widget.outlet.currencyCode,
                  ),
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              l10n.serverPricingNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                l10n.errorGeneric(_error!),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton(
              onPressed: cart.lines.isEmpty || _submitting ? null : _placeOrder,
              child: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.placeOrder),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showOrderPlacedDialog(
  BuildContext context,
  OrderDetailDto detail,
) {
  final l10n = RamuLocalizations.of(context);
  final order = detail.order;
  final currency = order.currencyCode;

  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.orderPlacedTitle(order.displayCode)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: RamuMascot(
                pose: RamuMascotPose.baristaWelcome,
                size: 88,
                borderRadius: 14,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${l10n.subtotalLabel}: ${CurrencyFormatter.formatMoney(order.subtotalAmount, currency)}',
            ),
            if (order.discountAmount > 0)
              Text(
                '${l10n.discountLabel}: -${CurrencyFormatter.formatMoney(order.discountAmount, currency)}',
              ),
            Text(
              '${l10n.taxLabel}: ${CurrencyFormatter.formatMoney(order.taxAmount, currency)}',
            ),
            const Divider(),
            Text(
              '${l10n.totalDueLabel}: ${CurrencyFormatter.formatMoney(order.totalAmount, currency)}',
              style: Theme.of(ctx)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(l10n.orderPlacedNote),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(l10n.close),
        ),
      ],
    ),
  );
}
