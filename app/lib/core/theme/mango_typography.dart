import 'package:flutter/material.dart';

import 'mango_colors.dart';
import 'mango_tokens.dart';

/// [TextTheme] base del sistema NOIR.
///
/// Los slots "display/headline" usan Playfair Display; el resto, DM Sans.
/// Los widgets editoriales (BigNumber, Overline, MonoLine) definen sus propios
/// estilos vía [MangoTextStyles] cuando se salen de esta escala.
TextTheme mangoTextTheme(MangoColors c) {
  return TextTheme(
    displayLarge: TextStyle(
      fontFamily: MangoFonts.display,
      fontSize: MangoType.giant,
      height: MangoType.tightLead,
      fontWeight: FontWeight.w400,
      letterSpacing: -2,
    ),
    displayMedium: TextStyle(
      fontFamily: MangoFonts.display,
      fontSize: MangoType.display,
      height: MangoType.tightLead,
      fontWeight: FontWeight.w400,
      letterSpacing: -1.5,
    ),
    displaySmall: TextStyle(
      fontFamily: MangoFonts.display,
      fontSize: MangoType.h1,
      height: MangoType.snug,
      fontWeight: FontWeight.w500,
    ),
    headlineMedium: TextStyle(
      fontFamily: MangoFonts.display,
      fontSize: MangoType.h2,
      height: MangoType.snug,
      fontWeight: FontWeight.w500,
    ),
    titleLarge: const TextStyle(
      fontFamily: MangoFonts.ui,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: const TextStyle(
      fontFamily: MangoFonts.ui,
      fontSize: MangoType.body,
      height: 1.4,
      fontWeight: FontWeight.w400,
    ),
    bodyMedium: const TextStyle(
      fontFamily: MangoFonts.ui,
      fontSize: MangoType.body,
      height: 1.4,
      fontWeight: FontWeight.w400,
    ),
    bodySmall: const TextStyle(
      fontFamily: MangoFonts.ui,
      fontSize: MangoType.small,
      height: 1.4,
      fontWeight: FontWeight.w400,
    ),
    labelLarge: const TextStyle(
      fontFamily: MangoFonts.ui,
      fontSize: MangoType.small,
      fontWeight: FontWeight.w600,
      letterSpacing: 1,
    ),
    labelSmall: const TextStyle(
      fontFamily: MangoFonts.mono,
      fontSize: MangoType.tiny,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.8,
    ),
  ).apply(bodyColor: c.paper, displayColor: c.paper);
}

/// Estilos editoriales fuera de la escala Material — se usan directo en widgets.
abstract final class MangoTextStyles {
  /// Número hero en Playfair (BigNumber). [size] viene de [MangoType].
  static TextStyle hero(Color color, {double size = MangoType.gigantic}) {
    return TextStyle(
      fontFamily: MangoFonts.display,
      fontSize: size,
      height: MangoType.tightLead,
      fontWeight: FontWeight.w400,
      letterSpacing: -4,
      color: color,
    );
  }

  /// Overline / label uppercase con tracking (DM Sans).
  static TextStyle overline(Color color, {double size = 10}) {
    return TextStyle(
      fontFamily: MangoFonts.ui,
      fontSize: size,
      fontWeight: FontWeight.w600,
      letterSpacing: 2.2,
      color: color,
    );
  }

  /// Línea monoespaciada para datos: patentes, fechas, códigos.
  static TextStyle mono(Color color, {double size = 13}) {
    return TextStyle(
      fontFamily: MangoFonts.mono,
      fontSize: size,
      letterSpacing: 1,
      color: color,
    );
  }
}
