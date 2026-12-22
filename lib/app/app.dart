import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/analytics/analytics_screen.dart';
import '../features/assets/asset_screen.dart';
import '../features/capture/capture_sheet.dart';
import '../features/capture/recording_screen.dart';
import '../features/capture/smart_photo_screen.dart';
import '../features/home/home_screen.dart';
import '../features/map/map_screen.dart';
import '../features/photos/gallery_screen.dart';
import '../features/photos/photo_screen.dart';
import '../features/replay/replay_screen.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/trips/trips_screen.dart';
import '../features/welcome/welcome_screen.dart';
import '../widgets/components.dart';
import 'providers.dart';
import 'theme.dart';

final _root = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: _root,
    initialLocation: '/start',
    routes: [
      GoRoute(path: '/start', builder: (_, _) => const StartGate()),
      GoRoute(
        path: '/welcome',
        pageBuilder: (_, s) => CustomTransitionPage(
          key: s.pageKey,
          transitionDuration: const Duration(milliseconds: 450),
          transitionsBuilder: (_, a, _, child) =>
              FadeTransition(opacity: a, child: child),
          child: const WelcomeScreen(),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => TabShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/map', builder: (_, _) => const MapScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/trips', builder: (_, _) => const TripsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/analytics',
                builder: (_, _) => const AnalyticsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/record',
        parentNavigatorKey: _root,
        builder: (_, s) => RecordingScreen(
          gpsOnly: s.uri.queryParameters['mode'] == 'gps',
          sample: s.uri.queryParameters['sample'] == '1',
        ),
      ),
      GoRoute(path: '/smart-photo', builder: (_, _) => const SmartPhotoScreen()),
      GoRoute(path: '/gallery', builder: (_, _) => const GalleryScreen()),
      GoRoute(
        path: '/photo/:id',
        builder: (_, s) => PhotoScreen(tripId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/trip/:id',
        builder: (_, s) => ReplayScreen(
          tripId: s.pathParameters['id']!,
          startUs: int.tryParse(s.uri.queryParameters['t'] ?? ''),
          selectKey: s.uri.queryParameters['select'],
        ),
        routes: [
          GoRoute(
            path: 'asset/:key',
            builder: (_, s) => AssetScreen(
              tripId: s.pathParameters['id']!,
              observationKey: s.pathParameters['key']!,
            ),
          ),
        ],
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/about', builder: (_, _) => const AboutScreen()),
    ],
    errorBuilder: (c, _) => Scaffold(
      body: StateMessage(
        icon: Icons.explore_off_rounded,
        title: 'This page does not exist',
        action: SecondaryButton(
          label: 'Go home',
          onTap: () => c.go('/home'),
        ),
      ),
    ),
  );
  ref.onDispose(router.dispose);
  return router;
});

class SafasifoooApp extends ConsumerWidget {
  const SafasifoooApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Safasifooo AI',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    routerConfig: ref.watch(routerProvider),
    builder: (_, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: child!,
    ),
  );
}

/// Waits for start-up, then opens the welcome screen or home.
class StartGate extends ConsumerWidget {
  const StartGate({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boot = ref.watch(bootstrapProvider);
    ref.listen(bootstrapProvider, (_, v) {
      if (v.hasValue && !v.isLoading) _go(context, ref);
    });
    return Scaffold(
      body: boot.hasError
          ? StateMessage(
              icon: Icons.storage_rounded,
              title: 'Local storage could not be opened',
              body: 'Your recordings have not been changed.',
              action: SecondaryButton(
                label: 'Try again',
                onTap: () => ref.invalidate(bootstrapProvider),
              ),
            )
          : const StateMessage(
              icon: Icons.route_rounded,
              title: 'Preparing your surveys',
              loading: true,
            ),
    );
  }

  void _go(BuildContext context, WidgetRef ref) => context.go(
    ref.read(settingsProvider).onboarded ? '/home' : '/welcome',
  );
}

class TabShell extends StatelessWidget {
  const TabShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const _items = [
    (Icons.home_rounded, 'Home'),
    (Icons.radio_button_checked_rounded, 'Capture'),
    (Icons.map_rounded, 'Map'),
    (Icons.route_rounded, 'Trips'),
    (Icons.insights_rounded, 'Analytics'),
  ];

  @override
  Widget build(BuildContext context) {
    // Capture opens a choice instead of a page, so it has no branch.
    int branch(int i) => i == 0 ? 0 : i - 1;
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: SColors.navyDeep,
          border: Border(top: BorderSide(color: SColors.hairline, width: .7)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              for (final (i, e) in _items.indexed)
                Expanded(
                  child: Pressable(
                    label: e.$2,
                    selected: i != 1 && branch(i) == shell.currentIndex,
                    onTap: () => i == 1
                        ? showCaptureSheet(context)
                        : shell.goBranch(
                            branch(i),
                            initialLocation: branch(i) == shell.currentIndex,
                          ),
                    child: _TabItem(
                      icon: e.$1,
                      label: e.$2,
                      active: i != 1 && branch(i) == shell.currentIndex,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({required this.icon, required this.label, required this.active});
  final IconData icon;
  final String label;
  final bool active;
  @override
  Widget build(BuildContext context) {
    final c = active ? SColors.teal : SColors.faint;
    return Padding(
      padding: const EdgeInsets.only(top: 9, bottom: 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: c, size: 25),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            textScaler: MediaQuery.textScalerOf(
              context,
            ).clamp(maxScaleFactor: 1.2),
            style: SText.caption.copyWith(fontSize: 11, color: c),
          ),
        ],
      ),
    );
  }
}
