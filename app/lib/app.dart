import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/mango_theme.dart';
import 'core/theme/theme_mode_provider.dart';

/// Raíz de la app MANGO. Tema NOIR dark-first; el light es la inversión.
class MangoApp extends ConsumerWidget {
  const MangoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode mode = ref.watch(appThemeModeProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'MANGO',
      debugShowCheckedModeBanner: false,
      theme: mangoTheme(dark: false),
      darkTheme: mangoTheme(dark: true),
      themeMode: mode,
      routerConfig: router,
    );
  }
}
