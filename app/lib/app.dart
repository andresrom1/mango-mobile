import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/theme/mango_theme.dart';
import 'core/theme/theme_mode_provider.dart';

/// Raíz de la app MANGO. Tema NOIR dark-first; el light es la inversión.
class MangoApp extends ConsumerStatefulWidget {
  const MangoApp({super.key});

  @override
  ConsumerState<MangoApp> createState() => _MangoAppState();
}

class _MangoAppState extends ConsumerState<MangoApp> {
  late final GoRouter _router = createRouter();

  @override
  Widget build(BuildContext context) {
    final ThemeMode mode = ref.watch(appThemeModeProvider);
    return MaterialApp.router(
      title: 'MANGO',
      debugShowCheckedModeBanner: false,
      theme: mangoTheme(dark: false),
      darkTheme: mangoTheme(dark: true),
      themeMode: mode,
      routerConfig: _router,
    );
  }
}
