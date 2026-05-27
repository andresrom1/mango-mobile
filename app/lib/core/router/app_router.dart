import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/dev/phase_placeholder.dart';
import '../../features/dev/style_gallery.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../shared/widgets/mango_bottom_nav.dart';
import '../../shared/widgets/mango_scaffold.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Tabs del bottom nav (orden = orden de branches). Spec §3.
const List<MangoNavItem> _navItems = [
  (icon: Icons.home_rounded, label: 'Inicio'),
  (icon: Icons.folder_outlined, label: 'Documentos'),
  (icon: Icons.warning_amber_rounded, label: 'Siniestro'),
  (icon: Icons.bolt_rounded, label: 'Alertas'),
  (icon: Icons.person_outline_rounded, label: 'Perfil'),
];

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/inicio',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _MangoShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/inicio', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/documentos',
                builder: (_, _) => const PhasePlaceholder(title: 'Documentos', phase: 'Fase 4.1'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/siniestro',
                builder: (_, _) => const PhasePlaceholder(title: 'Siniestro', phase: 'Fase 4.2'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/alertas',
                builder: (_, _) => const PhasePlaceholder(title: 'Alertas', phase: 'Fase 4.4'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/perfil',
                builder: (_, _) => const PhasePlaceholder(title: 'Perfil', phase: 'Fase auth'),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/style-gallery',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const StyleGalleryScreen(),
      ),
    ],
  );
}

/// Shell con bottom nav persistente sobre las 5 branches.
class _MangoShell extends StatelessWidget {
  const _MangoShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return MangoScaffold(
      safeAreaBottom: false,
      body: navigationShell,
      bottomNavigationBar: MangoBottomNav(
        items: _navItems,
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
