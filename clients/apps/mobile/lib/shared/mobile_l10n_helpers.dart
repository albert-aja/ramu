import 'package:ramu_core/ramu_core.dart';

extension MobileEnumLabels on RamuLocalizations {
  String orderStatusLabel(OrderStatus status) => switch (status) {
        OrderStatus.pendingPayment => orderStatusPending,
        OrderStatus.queued => orderStatusQueued,
        OrderStatus.preparing => orderStatusPreparing,
        OrderStatus.ready => orderStatusReady,
        OrderStatus.completed => orderStatusCompleted,
        OrderStatus.cancelled => orderStatusCancelled,
      };

  String fulfillmentLabel(FulfillmentType type) => switch (type) {
        FulfillmentType.dineIn => dineIn,
        FulfillmentType.pickup => pickup,
      };

  String couponStatusLabel(String status) => switch (status) {
        'available' => couponAvailable,
        'used' => couponUsed,
        'expired' => couponExpired,
        _ => status,
      };

  String ledgerEntryLabel(String entryType) => switch (entryType) {
        'earn' => ledgerEarn,
        'redeem' => ledgerRedeem,
        'expire' => ledgerExpire,
        'adjust' => ledgerAdjust,
        _ => entryType,
      };

  String reservationStatusLabel(String status) => switch (status) {
        'pending' => resStatusPending,
        'confirmed' => resStatusConfirmed,
        'seated' => resStatusSeated,
        'cancelled' => resStatusCancelled,
        'no_show' => resStatusNoShow,
        _ => status,
      };
}

String formatShortDate(DateTime dateTime) {
  final local = dateTime.toLocal();
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String formatDateTime(DateTime dateTime) {
  final local = dateTime.toLocal();
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return '${formatShortDate(local)} $hh:$mm';
}
