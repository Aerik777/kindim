import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatting.dart';
import 'barcode_scanner_view.dart';
import 'barcode_utils.dart';
import 'manual_barcode_dialog.dart';
import 'recent_scans.dart';

/// Home tab (plans.md §6.3): camera viewfinder, manual entry and recent scans.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  final _debouncer = ScanDebouncer();

  /// The camera starts when the user taps, not when the app opens:
  /// no permission prompt or battery use until they want to scan.
  bool _cameraOn = false;

  /// Handles a code from the camera.
  void _onDetect(String raw) {
    if (!_debouncer.accept(raw)) return;

    final code = extractGtin(raw);
    if (code == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text("That code isn't a product barcode.")),
        );
      return;
    }
    HapticFeedback.mediumImpact();
    _openProduct(code);
  }

  Future<void> _enterManually() async {
    final code = await showManualBarcodeDialog(context);
    if (code != null && mounted) _openProduct(code);
  }

  /// Stops the camera while the product screen is open, and restarts it on return.
  Future<void> _openProduct(String code) async {
    final wasOn = _cameraOn;
    setState(() => _cameraOn = false);
    await context.push('/scan/product/$code');
    if (mounted && wasOn) setState(() => _cameraOn = true);
  }

  @override
  Widget build(BuildContext context) {
    final recent = ref.watch(recentScansProvider).value ?? const [];
    final now = DateTime.now();
    final text = Theme.of(context).textTheme;

    // No AppBar on this screen, so set dark status-bar icons for the cream background.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              const _Header(),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 280,
                  child: _cameraOn
                      ? BarcodeScannerView(
                          onDetect: _onDetect,
                          onManualEntry: _enterManually,
                          onClose: () => setState(() => _cameraOn = false),
                        )
                      : _CameraOffCard(
                          onStart: () => setState(() => _cameraOn = true),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _enterManually,
                icon: const Icon(Icons.keyboard_outlined),
                label: const Text('Enter barcode manually'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Recent scans',
                style: text.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (recent.isEmpty)
                const Text('No scans yet. Scan your first product!')
              else
                for (final r in recent) ...[
                  _RecentScanTile(
                    scan: r,
                    now: now,
                    onTap: () => _openProduct(r.product.barcode!),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.lightTeal,
          child: Icon(Icons.eco, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Namaste 👋',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text('Eat better. Live healthier.'),
          ],
        ),
      ],
    );
  }
}

/// Shown until the user starts the camera.
class _CameraOffCard extends StatelessWidget {
  const _CameraOffCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      child: InkWell(
        onTap: onStart,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 170,
              height: 100,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.secondary, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.qr_code_scanner,
                color: Colors.white,
                size: 48,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Point your camera at a barcode',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Start camera'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentScanTile extends StatelessWidget {
  const _RecentScanTile({
    required this.scan,
    required this.now,
    required this.onTap,
  });

  final RecentScan scan;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final product = scan.product;
    final when = timeAgo(scan.scannedAt, now);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: const CircleAvatar(
          backgroundColor: AppColors.lightTeal,
          child: Icon(Icons.inventory_2_outlined, color: AppColors.primary),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          product.brand == null ? when : '${product.brand} · $when',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
