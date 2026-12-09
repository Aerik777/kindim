import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'manual_product_form.dart';
import 'product_details_view.dart';
import 'product_lookup_provider.dart';
import 'product_repository.dart';

/// Opened after a scan: shows the product, or the form to add it (plans.md §8.1).
class ProductScreen extends ConsumerWidget {
  const ProductScreen({super.key, required this.barcode});

  final String barcode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lookup = ref.watch(productLookupProvider(barcode));
    void retry() => ref.invalidate(productLookupProvider(barcode));

    return Scaffold(
      appBar: AppBar(
        title: Text(switch (lookup) {
          AsyncData(value: ProductNotFound(offline: false)) => 'Add product',
          _ => 'Product',
        }),
      ),
      body: switch (lookup) {
        AsyncData(value: ProductFound(:final product, :final mayBeOutdated)) =>
          ProductDetailsView(product: product, mayBeOutdated: mayBeOutdated),
        AsyncData(value: ProductNotFound(offline: true)) => _MessageView(
          icon: Icons.wifi_off,
          message:
              "You're offline, and this product isn't saved on your phone yet.",
          actions: [
            FilledButton(onPressed: retry, child: const Text('Try again')),
            OutlinedButton(
              onPressed: () => context.push('/scan/product/$barcode/add'),
              child: const Text('Add it yourself'),
            ),
          ],
        ),
        AsyncData(value: ProductNotFound()) => ManualProductForm(
          barcode: barcode,
          intro:
              "We couldn't find this product in Open Food Facts. "
              'Add it from the packet and it will be saved on your phone.',
          onSaved: retry,
        ),
        AsyncError() => _MessageView(
          icon: Icons.error_outline,
          message: 'Something went wrong while looking up this product.',
          actions: [
            FilledButton(onPressed: retry, child: const Text('Try again')),
          ],
        ),
        _ => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Looking up product…'),
            ],
          ),
        ),
      },
    );
  }
}

/// The manual form on its own screen, for when the user chooses to add a
/// product while offline.
class ManualProductScreen extends ConsumerWidget {
  const ManualProductScreen({super.key, required this.barcode});

  final String barcode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add product')),
      body: ManualProductForm(
        barcode: barcode,
        onSaved: () {
          ref.invalidate(productLookupProvider(barcode));
          context.pop();
        },
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.message,
    required this.actions,
  });

  final IconData icon;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ),
      ),
    );
  }
}
