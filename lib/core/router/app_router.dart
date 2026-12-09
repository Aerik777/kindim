import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/product/product_screen.dart';
import '../../features/scan/scan_screen.dart';
import '../widgets/placeholder_screen.dart';
import 'home_shell.dart';

/// The app's routes. A provider (not a global) so each ProviderScope,
/// including each test, gets a fresh router.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/scan',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/scan',
                builder: (context, state) => const ScanScreen(),
                routes: [
                  GoRoute(
                    path: 'product/:barcode',
                    builder: (context, state) => ProductScreen(
                      barcode: state.pathParameters['barcode']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'add',
                        builder: (context, state) => ManualProductScreen(
                          barcode: state.pathParameters['barcode']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/purchases',
                builder: (context, state) =>
                    const PlaceholderScreen(title: 'Purchases'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/insights',
                builder: (context, state) =>
                    const PlaceholderScreen(title: 'Insights'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) =>
                    const PlaceholderScreen(title: 'Profile'),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
