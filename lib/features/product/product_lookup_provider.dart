import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../scan/recent_scans.dart';
import 'product_repository.dart';

/// Looks up one barcode for the product screen, and adds found products to
/// Recent scans.
final productLookupProvider = FutureProvider.autoDispose
    .family<ProductLookup, String>((ref, barcode) async {
      final result = await ref
          .watch(productRepositoryProvider)
          .getByBarcode(barcode);
      if (result is ProductFound && ref.mounted) {
        await ref.read(recentScansProvider.notifier).record(barcode);
      }
      return result;
    });
