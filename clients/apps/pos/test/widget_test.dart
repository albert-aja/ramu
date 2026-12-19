import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ramu_core/ramu_core.dart';
import 'package:ramu_pos/main.dart';

void main() {
  testWidgets('renders POS/KDS mode toggle and API status', (tester) async {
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
        child: const RamuPosApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ramu POS / KDS'), findsOneWidget);
    expect(find.text('API: UP (ramu-api)'), findsOneWidget);
    await tester.tap(find.text('KDS'));
    await tester.pump();
    expect(find.text('Mode: KDS'), findsOneWidget);
  });
}
