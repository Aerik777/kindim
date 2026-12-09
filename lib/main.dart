import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/product/off_config.dart';

void main() {
  configureOpenFoodFacts();
  runApp(const ProviderScope(child: KindimApp()));
}
