enum OrderChannel {
  mobileApp('mobile_app'),
  pos('pos'),
  tableQr('table_qr');

  const OrderChannel(this.wireValue);
  final String wireValue;

  static OrderChannel fromWire(String value) =>
      values.firstWhere((e) => e.wireValue == value);
}

enum FulfillmentType {
  dineIn('dine_in'),
  pickup('pickup');

  const FulfillmentType(this.wireValue);
  final String wireValue;

  static FulfillmentType fromWire(String value) =>
      values.firstWhere((e) => e.wireValue == value);
}

enum OrderStatus {
  pendingPayment('pending_payment'),
  queued('queued'),
  preparing('preparing'),
  ready('ready'),
  completed('completed'),
  cancelled('cancelled');

  const OrderStatus(this.wireValue);
  final String wireValue;

  static OrderStatus fromWire(String value) =>
      values.firstWhere((e) => e.wireValue == value);
}

enum KdsStatus {
  queued('queued'),
  preparing('preparing'),
  ready('ready'),
  served('served');

  const KdsStatus(this.wireValue);
  final String wireValue;

  static KdsStatus fromWire(String value) =>
      values.firstWhere((e) => e.wireValue == value);
}

enum PrepStation {
  bar('bar'),
  kitchen('kitchen'),
  retail('retail');

  const PrepStation(this.wireValue);
  final String wireValue;

  static PrepStation fromWire(String value) =>
      values.firstWhere((e) => e.wireValue == value);
}

enum PaymentMethod {
  cash('cash'),
  card('card'),
  ewalletQr('ewallet_qr'),
  storeCredit('store_credit');

  const PaymentMethod(this.wireValue);
  final String wireValue;

  static PaymentMethod fromWire(String value) =>
      values.firstWhere((e) => e.wireValue == value);
}

enum StaffRole {
  owner('owner'),
  manager('manager'),
  cashier('cashier'),
  waiter('waiter'),
  barista('barista'),
  kitchen('kitchen');

  const StaffRole(this.wireValue);
  final String wireValue;

  static StaffRole fromWire(String value) =>
      values.firstWhere((e) => e.wireValue == value);
}
