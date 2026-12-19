import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

Future<bool> showCustomerAuthSheet(BuildContext context) async {
  final signedIn = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const CustomerAuthSheet(),
  );
  return signedIn ?? false;
}

class CustomerAuthSheet extends ConsumerStatefulWidget {
  const CustomerAuthSheet({super.key});

  @override
  ConsumerState<CustomerAuthSheet> createState() => _CustomerAuthSheetState();
}

class _CustomerAuthSheetState extends ConsumerState<CustomerAuthSheet> {
  static const String _devCustomerEmail = 'member@ramu.cafe';

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isSignUp = false;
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

    final authNotifier = ref.read(authControllerProvider.notifier);
    final env = ref.read(ramuEnvProvider);
    if (env.hasSupabaseConfig && RamuSupabase.isInitialized) {
      if (_isSignUp) {
        await authNotifier.signUpWithSupabase(
          email: email,
          password: _passwordController.text,
        );
      } else {
        await authNotifier.signInWithSupabase(
          email: email,
          password: _passwordController.text,
        );
      }
    } else {
      await authNotifier.signInDev(email);
    }

    if (!mounted) return;
    if (ref.read(authControllerProvider).isAuthenticated) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final env = ref.watch(ramuEnvProvider);
    final isDevMode = !env.hasSupabaseConfig || !RamuSupabase.isInitialized;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const RamuMascot(
                  pose: RamuMascotPose.baristaWelcome,
                  size: 56,
                  borderRadius: 12,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isSignUp
                            ? l10n.createAccount
                            : l10n.customerLoginTitle,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.customerLoginSubtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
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
                  : Text(_isSignUp ? l10n.createAccount : l10n.signIn),
            ),
            if (!isDevMode)
              TextButton(
                onPressed: () => setState(() => _isSignUp = !_isSignUp),
                child: Text(
                  _isSignUp ? l10n.switchToSignIn : l10n.switchToSignUp,
                ),
              ),
            if (_localError != null) ...[
              const SizedBox(height: 8),
              Text(
                _localError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (auth.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                l10n.errorGeneric(auth.errorMessage!),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (isDevMode) ...[
              const Divider(height: 28),
              Text(
                l10n.devQuickLoginTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.customerDevHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: auth.isLoading
                    ? null
                    : () async {
                        _emailController.text = _devCustomerEmail;
                        await ref
                            .read(authControllerProvider.notifier)
                            .signInDev(_devCustomerEmail);
                        if (!context.mounted) return;
                        if (ref.read(authControllerProvider).isAuthenticated) {
                          Navigator.of(context).pop(true);
                        }
                      },
                icon: const Icon(Icons.person_outline),
                label: const Text(_devCustomerEmail),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
