import 'package:flutter/material.dart';

import 'mango_colors.dart';
import 'mango_tokens.dart';
import 'mango_typography.dart';

/// Construye el [ThemeData] NOIR. Dark-first: [dark] = true es el canónico.
ThemeData mangoTheme({bool dark = true}) {
  final MangoColors c = dark ? MangoColors.dark : MangoColors.light;

  final ColorScheme scheme = ColorScheme(
    brightness: dark ? Brightness.dark : Brightness.light,
    primary: c.mango,
    onPrimary: Colors.white,
    secondary: c.mangoSoft,
    onSecondary: const Color(0xFF16110D),
    surface: c.inkSoft,
    onSurface: c.paper,
    error: c.bad,
    onError: Colors.white,
  );

  return ThemeData(
    brightness: scheme.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.ink,
    canvasColor: c.ink,
    fontFamily: MangoFonts.ui,
    textTheme: mangoTextTheme(c),
    extensions: <ThemeExtension<dynamic>>[c],
    splashColor: c.paperFaint,
    highlightColor: Colors.transparent,
    dividerTheme: DividerThemeData(color: c.hairline, thickness: 1, space: 1),
    iconTheme: IconThemeData(color: c.paper),
  );
}
