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
      child: const RamuMobileApp(),
    ),
  );
}

class RamuMobileApp extends StatelessWidget {
  const RamuMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ramu',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF4A3423),
        useMaterial3: true,
      ),
      home: const MobileSmokeScreen(),
    );
  }
}

class MobileSmokeScreen extends ConsumerWidget {
  const MobileSmokeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(apiHealthProvider);
    final env = ref.watch(ramuEnvProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ramu Customer')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('API: ${env.apiBaseUrl}'),
              const SizedBox(height: 12),
              Text(
                env.hasSupabaseConfig
                    ? 'Supabase: configured'
                    : 'Supabase: not configured (pass --dart-define)',
              ),
              const SizedBox(height: 20),
              healthAsync.when(
                data: (h) => Text('Status: ${h.status} (${h.service})'),
                loading: () => const CircularProgressIndicator(),
                error: (e, _) => Text('Offline / unreachable: $e'),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => ref.invalidate(apiHealthProvider),
                child: const Text('Refresh Health Check'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
