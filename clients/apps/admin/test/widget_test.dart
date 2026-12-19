import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ramu_admin/main.dart';
import 'package:ramu_core/ramu_core.dart';

void main() {
  testWidgets('renders admin smoke screen with API status', (tester) async {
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
        child: const RamuAdminApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ramu Back-Office'), findsOneWidget);
    expect(find.text('API: UP (ramu-api)'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Periksa Koneksi'), findsOneWidget);
  });
}
