import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_colors.dart';

/// Live camera that reports product barcodes and QR codes.
///
/// The camera only runs while this widget's tab is visible and the app is in
/// the foreground. It stops when the user switches tab or leaves the app.
class BarcodeScannerView extends StatefulWidget {
  const BarcodeScannerView({
    super.key,
    required this.onDetect,
    required this.onManualEntry,
    required this.onClose,
  });

  /// Called with the raw text of each barcode the camera sees.
  final void Function(String rawValue) onDetect;

  /// Shown as a way out when the camera can't be used.
  final VoidCallback onManualEntry;

  /// The close button: the parent removes this view, which stops the camera.
  final VoidCallback onClose;

  @override
  State<BarcodeScannerView> createState() => _BarcodeScannerViewState();
}

class _BarcodeScannerViewState extends State<BarcodeScannerView>
    with WidgetsBindingObserver {
  final _controller = MobileScannerController(
    autoStart: false,
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.qrCode,
      BarcodeFormat.dataMatrix,
    ],
  );

  bool _tabVisible = true;
  bool _appInForeground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // go_router turns tickers off for tabs that aren't showing.
    _tabVisible = TickerMode.valuesOf(context).enabled;
    _updateCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appInForeground = state == AppLifecycleState.resumed;
    _updateCamera();
  }

  void _updateCamera() {
    if (_tabVisible && _appInForeground) {
      unawaited(_controller.start().catchError((Object _) {}));
    } else {
      unawaited(_controller.stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller.dispose());
    super.dispose();
  }

  void _handleCapture(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        widget.onDetect(value);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _handleCapture,
          errorBuilder: (context, error) => _CameraError(
            error: error,
            onRetry: () =>
                unawaited(_controller.start().catchError((Object _) {})),
            onManualEntry: widget.onManualEntry,
          ),
        ),
        const IgnorePointer(child: Center(child: _ViewfinderFrame())),
        // Always shown, even if the camera failed, so the user can leave.
        Positioned(
          left: 8,
          top: 8,
          child: IconButton.filledTonal(
            tooltip: 'Close camera',
            onPressed: widget.onClose,
            icon: const Icon(Icons.close),
          ),
        ),
        Positioned(
          right: 8,
          top: 8,
          child: ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              if (!state.isRunning ||
                  state.torchState == TorchState.unavailable) {
                return const SizedBox.shrink();
              }
              final on = state.torchState == TorchState.on;
              return IconButton.filledTonal(
                tooltip: on ? 'Turn torch off' : 'Turn torch on',
                onPressed: () => unawaited(_controller.toggleTorch()),
                icon: Icon(on ? Icons.flash_on : Icons.flash_off),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ViewfinderFrame extends StatelessWidget {
  const _ViewfinderFrame();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: 140,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.secondary, width: 3),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

/// Shown instead of the camera when it can't start (plans.md §9).
class _CameraError extends StatelessWidget {
  const _CameraError({
    required this.error,
    required this.onRetry,
    required this.onManualEntry,
  });

  final MobileScannerException error;
  final VoidCallback onRetry;
  final VoidCallback onManualEntry;

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              denied ? Icons.no_photography_outlined : Icons.error_outline,
              color: AppColors.secondary,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              denied
                  ? 'Kindim needs the camera to scan barcodes. '
                        'Allow it in Settings › Apps › Kindim › Permissions.'
                  : 'The camera could not start.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.tonal(
                  onPressed: onRetry,
                  child: const Text('Try again'),
                ),
                FilledButton.tonal(
                  onPressed: onManualEntry,
                  child: const Text('Enter barcode'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
