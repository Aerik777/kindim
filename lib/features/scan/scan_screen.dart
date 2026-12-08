import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'recent_scans.dart';

/// Home tab (plans.md §6.3): camera viewfinder, manual entry and recent scans.
class ScanScreen extends ConsumerWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentScansProvider);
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
              const _ViewfinderCard(),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  // Day 3: open the manual barcode entry dialog.
                },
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
                  _RecentScanTile(scan: r),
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

/// Placeholder for the camera. Day 3 puts MobileScanner inside this card.
class _ViewfinderCard extends StatelessWidget {
  const _ViewfinderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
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
          const SizedBox(height: 4),
          const Text(
            'Camera coming soon',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _RecentScanTile extends StatelessWidget {
  const _RecentScanTile({required this.scan});

  final RecentScan scan;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: const CircleAvatar(
          backgroundColor: AppColors.lightTeal,
          child: Icon(Icons.inventory_2_outlined, color: AppColors.primary),
        ),
        title: Text(
          scan.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${scan.brand} · ${scan.scannedAgo}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // Day 5: open product details.
        },
      ),
    );
  }
}
