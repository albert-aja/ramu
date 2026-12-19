import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:ramu_core/ramu_core.dart';

import 'table_qr_parser.dart';

typedef TableQrScannerBuilder = Widget Function(
  BuildContext context,
  ValueChanged<String> onCodeDetected,
);

/// Optional override for injecting a fake scanner widget in tests.
final tableQrScannerBuilderProvider = Provider<TableQrScannerBuilder?>(
  (ref) => null,
);

bool isMobileScannerSupportedPlatform() {
  return kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;
}

class TableQrDialog extends ConsumerStatefulWidget {
  const TableQrDialog({
    super.key,
    this.initialCameraOpen = false,
  });

  final bool initialCameraOpen;

  @override
  ConsumerState<TableQrDialog> createState() => _TableQrDialogState();
}

class _TableQrDialogState extends ConsumerState<TableQrDialog> {
  final TextEditingController _tokenController = TextEditingController();
  bool _loading = false;
  String? _error;
  late bool _scannerOpen;
  String? _lastFailedToken;

  @override
  void initState() {
    super.initState();
    _scannerOpen = widget.initialCameraOpen;
  }

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  void _openCamera() {
    setState(() {
      _scannerOpen = true;
      _error = null;
      _lastFailedToken = null;
    });
  }

  void _closeCamera() {
    setState(() {
      _scannerOpen = false;
    });
  }

  void _scanAgain() {
    setState(() {
      _lastFailedToken = null;
      _error = null;
    });
  }

  void _handleScannedCode(String rawValue) {
    if (_loading || !mounted) {
      return;
    }
    final l10n = RamuLocalizations.of(context);
    final token = extractTableQrToken(rawValue);
    if (token == null || token.isEmpty) {
      setState(() => _error = l10n.tableQrInvalidError);
      return;
    }
    if (token == _lastFailedToken) {
      return;
    }
    _tokenController.text = token;
    setState(() {
      _scannerOpen = false;
    });
    unawaited(_connect(fromScan: true));
  }

  Future<void> _connect({bool fromScan = false}) async {
    final l10n = RamuLocalizations.of(context);
    final token = extractTableQrToken(_tokenController.text);
    if (token == null || token.isEmpty) {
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
        if (fromScan) {
          _lastFailedToken = token;
          _scannerOpen = true;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    final customBuilder = ref.watch(tableQrScannerBuilderProvider);
    final bool canScan =
        customBuilder != null || isMobileScannerSupportedPlatform();

    return AlertDialog(
      title: Text(l10n.tableQrTitle),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!_scannerOpen) ...[
                const Center(
                  child: RamuMascot(
                    pose: RamuMascotPose.hostTableQr,
                    size: 80,
                    borderRadius: 14,
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton.tonalIcon(
                  onPressed: canScan && !_loading ? _openCamera : null,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: Text(l10n.tableQrOpenCameraAction),
                ),
                if (!canScan) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.tableQrCameraUnavailable,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ] else ...[
                SizedBox(
                  height: 220,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: customBuilder != null
                        ? customBuilder(context, _handleScannedCode)
                        : (!isMobileScannerSupportedPlatform()
                            ? ColoredBox(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text(
                                      l10n.tableQrCameraUnavailable,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              )
                            : _LiveMobileQrScanner(
                                onCodeDetected: _handleScannedCode,
                              )),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.tableQrCameraHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: _loading ? null : _closeCamera,
                      icon: const Icon(Icons.close, size: 18),
                      label: Text(l10n.tableQrCloseCameraAction),
                    ),
                    if (_lastFailedToken != null)
                      TextButton.icon(
                        onPressed: _loading ? null : _scanAgain,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: Text(l10n.tableQrScanAgain),
                      ),
                  ],
                ),
              ],
              const Divider(height: 24),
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
                onChanged: (_) {
                  if (_lastFailedToken != null) {
                    setState(() => _lastFailedToken = null);
                  }
                },
                onSubmitted: (_) => unawaited(_connect()),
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
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _loading ? null : () => unawaited(_connect()),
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

class _LiveMobileQrScanner extends StatefulWidget {
  const _LiveMobileQrScanner({
    required this.onCodeDetected,
  });

  final ValueChanged<String> onCodeDetected;

  @override
  State<_LiveMobileQrScanner> createState() => _LiveMobileQrScannerState();
}

class _LiveMobileQrScannerState extends State<_LiveMobileQrScanner> {
  late final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const <BarcodeFormat>[BarcodeFormat.qrCode],
  );

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw != null && raw.isNotEmpty) {
        widget.onCodeDetected(raw);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = RamuLocalizations.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
          errorBuilder: (BuildContext context, MobileScannerException error) {
            final message =
                error.errorCode == MobileScannerErrorCode.permissionDenied
                    ? l10n.tableQrCameraPermissionDenied
                    : l10n.tableQrCameraUnavailable;
            return ColoredBox(
              color: Colors.black87,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const RamuMascot(
                        pose: RamuMascotPose.qrCameraFallback,
                        size: 64,
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        Center(
          child: IgnorePointer(
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2.5),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (BuildContext context, MobileScannerState state, _) {
              final torchAvailable =
                  state.torchState != TorchState.unavailable;
              final canSwitchCamera = (state.availableCameras ?? 2) > 1;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (torchAvailable)
                    IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                      ),
                      tooltip: l10n.tableQrToggleTorch,
                      onPressed: () => unawaited(_controller.toggleTorch()),
                      icon: Icon(
                        state.torchState == TorchState.on
                            ? Icons.flash_on
                            : Icons.flash_off,
                      ),
                    ),
                  if (canSwitchCamera)
                    IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                      ),
                      tooltip: l10n.tableQrSwitchCamera,
                      onPressed: () => unawaited(_controller.switchCamera()),
                      icon: const Icon(Icons.cameraswitch_outlined),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
