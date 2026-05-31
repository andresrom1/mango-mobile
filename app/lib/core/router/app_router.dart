import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/domain/auth_state.dart';
import '../../features/auth/presentation/link_dni_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/profile_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/claim/presentation/claim_screen.dart';
import '../../features/dev/style_gallery.dart';
import '../../features/documents/presentation/documents_screen.dart';
import '../../features/emergency/presentation/contacts_screen.dart';
import '../../features/emergency/presentation/emergency_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/shared_risk/presentation/manage_conductors_screen.dart';
import '../../features/weather/presentation/alertas_config_screen.dart';
import '../../features/weather/presentation/alertas_screen.dart';
import '../../shared/widgets/mango_bottom_nav.dart';
import '../../shared/widgets/mango_scaffold.dart';

part 'app_router.g.dart';

/// Key del navigator raíz. Público para poder navegar desde fuera del árbol de
/// widgets (p. ej. al tocar la notificación local de un aviso meteo).
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Tabs del bottom nav (orden = orden de branches). Spec §3.
const List<MangoNavItem> _navItems = [
  (icon: Icons.home_rounded, label: 'Inicio'),
  (icon: Icons.folder_outlined, label: 'Documentos'),
  (icon: Icons.warning_amber_rounded, label: 'Siniestro'),
  (icon: Icons.bolt_rounded, label: 'Alertas'),
];

/// Rutas que se pueden ver SIN sesión iniciada (o con sesión a medio armar).
const Set<String> _unauthedPaths = {'/splash', '/login', '/vincular'};

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  // Bridge Riverpod → Listenable para que go_router re-evalúe redirect
  // cuando cambie el AuthState.
  final notifier = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => notifier.value++);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;

      switch (auth) {
        case AuthUnknown():
          return loc == '/splash' ? null : '/splash';
        case AuthUnauthenticated():
          return loc == '/login' ? null : '/login';
        case AuthAuthenticated(linked: false):
          return loc == '/vincular' ? null : '/vincular';
        case AuthAuthenticated(linked: true):
          if (_unauthedPaths.contains(loc)) return '/inicio';
          return null;
      }
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/vincular', builder: (_, _) => const LinkDniScreen()),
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
                builder: (_, _) => const DocumentsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/siniestro',
                builder: (_, _) => const ClaimScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/alertas',
                builder: (_, _) => const AlertasScreen(),
              ),
            ],
          ),
        ],
      ),
      // Perfil salió del bottom nav: se abre como pantalla full (push) desde el
      // avatar en el header de Inicio. Vive sobre el navigator raíz.
      GoRoute(
        path: '/perfil',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, _) => const ProfileScreen(),
        routes: [
          GoRoute(
            path: 'alertas',
            builder: (_, _) => const AlertasConfigScreen(),
          ),
        ],
      ),
      // Necesito Ayuda (spec v2 §4.3): pantalla full sobre el navigator raíz,
      // alcanzada desde el botón central del bottom nav y la EmergencyBar.
      GoRoute(
        path: '/ayuda',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, _) => const EmergencyScreen(),
        routes: [
          GoRoute(
            path: 'contactos',
            builder: (_, _) => const ContactsScreen(),
          ),
        ],
      ),
      // Vehículo Compartido (spec v2 §4.6): gestión de "Personas con acceso" a
      // un vehículo propio. Se alcanza desde la card de póliza en Inicio.
      GoRoute(
        path: '/vehiculo-compartido/:polizaId',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, state) {
          final polizaId = int.parse(state.pathParameters['polizaId']!);
          final extra = state.extra as ({String label, String patente})?;
          return ManageConductorsScreen(
            polizaId: polizaId,
            vehicleLabel: extra?.label ?? 'Vehículo',
            patente: extra?.patente ?? '',
          );
        },
      ),
      GoRoute(
        path: '/style-gallery',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, _) => const StyleGalleryScreen(),
      ),
    ],
  );
}

/// Shell con bottom nav persistente sobre las 4 branches.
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
        // Botón central de emergencia → "Necesito Ayuda" sobre el navigator raíz.
        onCenterTap: () => rootNavigatorKey.currentContext?.push('/ayuda'),
      ),
    );
  }
}
