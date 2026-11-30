import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/auth_screens.dart';
import 'features/crops/crops_screen.dart';
import 'features/farms/farm_screen.dart';
import 'features/home/home_screen.dart';
import 'features/mandi/mandi_screens.dart';
import 'features/market/market_screen.dart';
import 'features/plan/plan_screen.dart';
import 'features/sell/sell_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/soil/soil_screen.dart';
import 'core/theme.dart';
import 'models/models.dart';
import 'state/providers.dart';
import 'widgets/common.dart';

const _public = {'/welcome', '/login'};

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authProvider.select((s) => s.loggedIn), (_, _) => refresh.value++);

  StatefulShellBranch tab(String path, Widget screen) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => screen)],
  );

  final router = GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.matchedLocation;
      if (path == '/settings') return null; // the server address must be reachable when logged out
      final loggedIn = ref.read(authProvider).loggedIn;
      if (!loggedIn) return _public.contains(path) ? null : '/welcome';
      return _public.contains(path) || path == '/' ? '/home' : null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(
        path: '/login',
        builder: (_, state) => LoginScreen(register: state.uri.queryParameters['mode'] == 'register'),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          tab('/home', const HomeScreen()),
          tab('/crops', const CropsScreen()),
          tab('/plan', const PlanScreen()),
          tab('/sell', const SellScreen()),
          tab('/prices', const MarketScreen()),
        ],
      ),
      GoRoute(
        path: '/farm',
        builder: (_, state) => FarmScreen(farm: state.extra is Farm ? state.extra! as Farm : null),
      ),
      GoRoute(path: '/soil', builder: (_, _) => const SoilScreen()),
      GoRoute(
        path: '/crop/:crop',
        builder: (_, state) => CropDetailScreen(crop: state.pathParameters['crop']!),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/mandi', builder: (_, _) => const MandiScreen()),
      GoRoute(path: '/mandi/new', builder: (_, _) => const NewListingScreen()),
      GoRoute(
        path: '/mandi/listing/:id',
        builder: (_, state) => ListingScreen(id: int.tryParse(state.pathParameters['id']!) ?? 0),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    NavigationDestination item(String key, IconData icon, IconData selected, String label) =>
        NavigationDestination(key: Key('nav-$key'), icon: Icon(icon), selectedIcon: Icon(selected), label: label);
    return Scaffold(
      body: shell,
      backgroundColor: context.colors.surface,
      // a floating dark bar with a lime pill on the current tab
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(color: nightField.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: [
                item('home', Icons.home_outlined, Icons.home, l.navHome),
                item('crops', Icons.eco_outlined, Icons.eco, l.navCrops),
                item('plan', Icons.pie_chart_outline, Icons.pie_chart, l.navPlan),
                item('sell', Icons.local_shipping_outlined, Icons.local_shipping, l.navSell),
                item('prices', Icons.storefront_outlined, Icons.storefront, l.navPrices),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
