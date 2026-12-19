import 'package:ramu_core/ramu_core.dart';

extension AdminEnumLabels on RamuLocalizations {
  String staffRoleLabel(StaffRole role) => switch (role) {
        StaffRole.owner => roleOwner,
        StaffRole.manager => roleManager,
        StaffRole.cashier => roleCashier,
        StaffRole.waiter => roleWaiter,
        StaffRole.barista => roleBarista,
        StaffRole.kitchen => roleKitchen,
      };
}

String fmtDate(DateTime dt) {
  final l = dt.toLocal();
  final y = l.year.toString().padLeft(4, '0');
  final m = l.month.toString().padLeft(2, '0');
  final d = l.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String fmtDateTime(DateTime dt) {
  final l = dt.toLocal();
  final hh = l.hour.toString().padLeft(2, '0');
  final mm = l.minute.toString().padLeft(2, '0');
  return '${fmtDate(l)} $hh:$mm';
}
