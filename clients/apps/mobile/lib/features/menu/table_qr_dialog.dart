import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ramu_core/ramu_core.dart';

class TableQrDialog extends ConsumerStatefulWidget {
  const TableQrDialog({super.key});

  @override
  ConsumerState<TableQrDialog> createState() => _TableQrDialogState();
}

class _TableQrDialogState extends ConsumerState<TableQrDialog> {
  final TextEditingController _tokenController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final l10n = RamuLocalizations.of(context);
    final token = _tokenController.text.trim();
    if (token.isEmpty) {
      setState(() => _error = l10n.tableQrInvalidError);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final ctx = await ref.read(ramuApiClientProvider).resolveTableQr(token);
      if (!mounted) return;
      setState(() => _loading = false);
      Navigator.of(context).pop(ctx);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = l10n.tableQrInvalidError;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.tableQrTitle),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.tableQrHint,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tokenController,
              decoration: InputDecoration(
                labelText: l10n.tableQrTokenLabel,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.qr_code_2),
              ),
              onSubmitted: (_) => _connect(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _loading ? null : _connect,
          child: _loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.tableQrConnect),
        ),
      ],
    );
  }
}
