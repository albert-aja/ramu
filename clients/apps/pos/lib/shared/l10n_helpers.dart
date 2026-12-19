import 'package:ramu_core/ramu_core.dart';

extension RamuEnumLabels on RamuLocalizations {
  String staffRoleLabel(StaffRole role) => switch (role) {
        StaffRole.owner => roleOwner,
        StaffRole.manager => roleManager,
        StaffRole.cashier => roleCashier,
        StaffRole.waiter => roleWaiter,
        StaffRole.barista => roleBarista,
        StaffRole.kitchen => roleKitchen,
      };

  String orderStatusLabel(OrderStatus status) => switch (status) {
        OrderStatus.pendingPayment => orderStatusPending,
        OrderStatus.queued => orderStatusQueued,
        OrderStatus.preparing => orderStatusPreparing,
        OrderStatus.ready => orderStatusReady,
        OrderStatus.completed => orderStatusCompleted,
        OrderStatus.cancelled => orderStatusCancelled,
      };

  String kdsStatusLabel(KdsStatus status) => switch (status) {
        KdsStatus.queued => kdsStatusQueued,
        KdsStatus.preparing => kdsStatusPreparing,
        KdsStatus.ready => kdsStatusReady,
        KdsStatus.served => kdsStatusServed,
      };

  String stationLabel(PrepStation station) => switch (station) {
        PrepStation.bar => kdsStationBar,
        PrepStation.kitchen => kdsStationKitchen,
        PrepStation.retail => kdsStationRetail,
      };

  String paymentMethodLabel(PaymentMethod method) => switch (method) {
        PaymentMethod.cash => paymentMethodCash,
        PaymentMethod.card => paymentMethodCard,
        PaymentMethod.ewalletQr => paymentMethodEwallet,
        PaymentMethod.storeCredit => paymentMethodStoreCredit,
      };

  String fulfillmentLabel(FulfillmentType type) => switch (type) {
        FulfillmentType.dineIn => dineIn,
        FulfillmentType.pickup => pickup,
      };
}
