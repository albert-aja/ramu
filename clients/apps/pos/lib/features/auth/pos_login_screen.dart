import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

import '../../shared/language_toggle_button.dart';
import '../pickup_board/pickup_board_screen.dart';

class PosLoginScreen extends ConsumerStatefulWidget {
  const PosLoginScreen({super.key});

  @override
  ConsumerState<PosLoginScreen> createState() => _PosLoginScreenState();
}

class _PosLoginScreenState extends ConsumerState<PosLoginScreen> {
  static const List<String> _devStaffEmails = <String>[
    'cashier.scbd@ramu.cafe',
    'manager.scbd@ramu.cafe',
    'barista.scbd@ramu.cafe',
    'kitchen.scbd@ramu.cafe',
  ];

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = RamuLocalizations.of(context);
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _localError = l10n.invalidCredentials);
      return;
    }
    setState(() => _localError = null);
    final env = ref.read(ramuEnvProvider);
    if (env.hasSupabaseConfig && RamuSupabase.isInitialized) {
      await ref.read(authControllerProvider.notifier).signInWithSupabase(
            email: email,
            password: _passwordController.text,
          );
    } else {
      await ref.read(authControllerProvider.notifier).signInDev(email);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final env = ref.watch(ramuEnvProvider);
    final healthAsync = ref.watch(apiHealthProvider);
    final isDevMode = !env.hasSupabaseConfig || !RamuSupabase.isInitialized;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitlePos),
        actions: const [LanguageToggleButton()],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: RamuMascot(
                        pose: RamuMascotPose.ensembleCrew,
                        size: 88,
                        borderRadius: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.loginTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.loginSubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    healthAsync.when(
                      data: (h) => Row(
                        children: [
                          Icon(
                            Icons.circle,
                            size: 10,
                            color: h.isUp ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 8),
                          Text(l10n.healthStatusUp(h.status, h.service)),
                        ],
                      ),
                      loading: () => Text(l10n.loading),
                      error: (e, _) => Text(
                        l10n.apiOffline(e.toString()),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: l10n.emailLabel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    if (!isDevMode) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: l10n.passwordLabel,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: auth.isLoading ? null : _submit,
                      child: auth.isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.signIn),
                    ),
                    if (_localError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _localError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    if (auth.errorMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.errorGeneric(auth.errorMessage!),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    if (isDevMode) ...[
                      const Divider(height: 32),
                      Text(
                        l10n.devQuickLoginTitle,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.devQuickLoginHint,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final email in _devStaffEmails)
                            ActionChip(
                              label: Text(email.split('@').first),
                              onPressed: auth.isLoading
                                  ? null
                                  : () {
                                      _emailController.text = email;
                                      ref
                                          .read(authControllerProvider.notifier)
                                          .signInDev(email);
                                    },
                            ),
                        ],
                      ),
                    ],
                    const Divider(height: 28),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => const PickupBoardScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.tv),
                      label: Text(l10n.pickupBoardLaunchAction),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
