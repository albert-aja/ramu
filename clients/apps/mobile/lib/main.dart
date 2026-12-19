import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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

class RamuMobileApp extends ConsumerWidget {
  const RamuMobileApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return MaterialApp(
      onGenerateTitle: (context) => RamuLocalizations.of(context).appTitleMobile,
      locale: locale,
      supportedLocales: RamuLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        RamuLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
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
    final l10n = RamuLocalizations.of(context);
    final healthAsync = ref.watch(apiHealthProvider);
    final env = ref.watch(ramuEnvProvider);
    final locale = ref.watch(localeProvider);
    final isId = locale.languageCode == 'id';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitleMobile),
        actions: [
          TextButton.icon(
            onPressed: () {
              ref.read(localeProvider.notifier).state =
                  isId ? const Locale('en') : const Locale('id');
            },
            icon: const Icon(Icons.language, size: 18),
            label: Text(isId ? l10n.langIndonesian : l10n.langEnglish),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.apiLabel(env.apiBaseUrl)),
              const SizedBox(height: 12),
              Text(
                env.hasSupabaseConfig
                    ? l10n.supabaseConfigured
                    : l10n.supabaseNotConfigured,
              ),
              const SizedBox(height: 20),
              healthAsync.when(
                data: (h) => Text(l10n.healthStatusUp(h.status, h.service)),
                loading: () => const CircularProgressIndicator(),
                error: (e, _) => Text(l10n.apiOffline(e.toString())),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => ref.invalidate(apiHealthProvider),
                child: Text(l10n.refreshHealthCheck),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
