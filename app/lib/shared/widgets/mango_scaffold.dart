import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';

/// Scaffold base NOIR: fondo `ink` y [SafeArea]. Centraliza el chrome común
/// para no repetir colores de fondo en cada pantalla.
class MangoScaffold extends StatelessWidget {
  const MangoScaffold({
    super.key,
    required this.body,
    this.bottomNavigationBar,
    this.safeAreaBottom = true,
  });

  final Widget body;
  final Widget? bottomNavigationBar;
  final bool safeAreaBottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.ink,
      body: SafeArea(bottom: safeAreaBottom, child: body),
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
