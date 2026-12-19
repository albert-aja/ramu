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
      child: const RamuPosApp(),
    ),
  );
}

enum _PosMode { pos, kds }

class RamuPosApp extends StatelessWidget {
  const RamuPosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ramu POS & KDS',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF2B4C3B),
        useMaterial3: true,
      ),
      home: const PosSmokeScreen(),
    );
  }
}

class PosSmokeScreen extends ConsumerStatefulWidget {
  const PosSmokeScreen({super.key});

  @override
  ConsumerState<PosSmokeScreen> createState() => _PosSmokeScreenState();
}

class _PosSmokeScreenState extends ConsumerState<PosSmokeScreen> {
  _PosMode _mode = _PosMode.pos;

  @override
  Widget build(BuildContext context) {
    final healthAsync = ref.watch(apiHealthProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ramu POS / KDS')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentedButton<_PosMode>(
              segments: const [
                ButtonSegment(value: _PosMode.pos, label: Text('POS')),
                ButtonSegment(value: _PosMode.kds, label: Text('KDS')),
              ],
              selected: {_mode},
              onSelectionChanged: (sel) => setState(() => _mode = sel.first),
            ),
            const SizedBox(height: 20),
            Text('Mode: ${_mode.name.toUpperCase()}'),
            const SizedBox(height: 12),
            healthAsync.when(
              data: (h) => Text('API: ${h.status} (${h.service})'),
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Offline / unreachable: $e'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => ref.invalidate(apiHealthProvider),
              child: const Text('Check API'),
            ),
          ],
        ),
      ),
    );
  }
}
