import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import 'features/auth/admin_login_screen.dart';
import 'features/shell/admin_shell_screen.dart';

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

class RamuAdminApp extends ConsumerWidget {
  const RamuAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final auth = ref.watch(authControllerProvider);

    return MaterialApp(
      onGenerateTitle: (context) => RamuLocalizations.of(context).appTitleAdmin,
      locale: locale,
      supportedLocales: RamuLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        RamuLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1F3A52),
        useMaterial3: true,
      ),
      home: auth.isAuthenticated
          ? const AdminShellScreen()
          : const AdminLoginScreen(),
    );
  }
}
