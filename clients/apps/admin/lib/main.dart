import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final env = RamuEnv.fromEnvironment();
  await RamuSupabase.initializeIfConfigured(env);
  runApp(
    ProviderScope(
      overrides: [ramuEnvProvider.overrideWithValue(env)],
      child: const RamuAdminApp(),
    ),
  );
}

class RamuAdminApp extends StatelessWidget {
  const RamuAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ramu Back-Office',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1F3A52),
        useMaterial3: true,
      ),
      home: const AdminSmokeScreen(),
    );
  }
}

class AdminSmokeScreen extends ConsumerWidget {
  const AdminSmokeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(apiHealthProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ramu Back-Office')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Management Console (Phase 1 Skeleton)'),
            const SizedBox(height: 12),
            healthAsync.when(
              data: (h) => Text('API: ${h.status} (${h.service})'),
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Offline / unreachable: $e'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => ref.invalidate(apiHealthProvider),
              child: const Text('Verify Connection'),
            ),
          ],
        ),
      ),
    );
  }
}
