import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

class LanguageToggleButton extends ConsumerWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final l10n = RamuLocalizations.of(context);
    final isId = locale.languageCode == 'id';
    return TextButton.icon(
      onPressed: () {
        ref.read(localeProvider.notifier).state =
            isId ? const Locale('en') : const Locale('id');
      },
      icon: const Icon(Icons.language, size: 18),
      label: Text(isId ? l10n.langIndonesian : l10n.langEnglish),
    );
  }
}
