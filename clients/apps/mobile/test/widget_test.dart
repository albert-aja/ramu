import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ramu_core/ramu_core.dart';
import 'package:ramu_mobile/main.dart';

void main() {
  testWidgets('renders mobile smoke screen with health status', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiHealthProvider.overrideWith(
            (ref) async => HealthResponse(
              status: 'UP',
              service: 'ramu-api',
              timestamp: DateTime.utc(2026, 12, 19),
            ),
          ),
        ],
        child: const RamuMobileApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ramu Customer'), findsOneWidget);
    expect(find.text('Status: UP (ramu-api)'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Ramu Pelanggan'), findsOneWidget);
  });
}
