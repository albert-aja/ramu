import 'package:flutter/material.dart';
import 'package:ramu_core/ramu_core.dart';

class ManagerPinInput {
  const ManagerPinInput({required this.pin, required this.reason});

  final String pin;
  final String reason;
}

class ManagerPinDialog extends StatefulWidget {
  const ManagerPinDialog({super.key});

  @override
  State<ManagerPinDialog> createState() => _ManagerPinDialogState();
}

class _ManagerPinDialogState extends State<ManagerPinDialog> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = RamuLocalizations.of(context);
    final pin = _pinController.text.trim();
    final reason = _reasonController.text.trim();
    if (pin.isEmpty || reason.isEmpty) {
      setState(() => _error = l10n.pinRequiredError);
      return;
    }
    Navigator.of(context).pop(ManagerPinInput(pin: pin, reason: reason));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.managerPinTitle),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Center(
                child: RamuMascot(
                  pose: RamuMascotPose.managerPinLock,
                  size: 68,
                  borderRadius: 12,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.managerPinLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _reasonController,
                decoration: InputDecoration(
                  labelText: l10n.reasonLabel,
                  border: const OutlineInputBorder(),
                ),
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
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.confirm),
        ),
      ],
    );
  }
}
