/// Tokens de diseño del sistema NOIR (v2). Port de `mango-tokens.jsx`.
///
/// Solo contiene lo que NO cambia entre dark y light: familias tipográficas
/// y la escala de tamaños editorial. Los colores viven en [MangoColors]
/// porque sí se invierten entre temas.
library;

/// Familias tipográficas. Los nombres deben coincidir con `family:` del pubspec.
abstract final class MangoFonts {
  /// Display / títulos. Variable font, eje wght.
  static const String display = 'Playfair Display';

  /// Texto de UI por defecto.
  static const String ui = 'DM Sans';

  /// Labels, datos monoespaciados (patentes, fechas, códigos).
  static const String mono = 'JetBrains Mono';
}

/// Escala tipográfica editorial. Los tamaños "display" son ruidosos a propósito.
abstract final class MangoType {
  // Números hero / display.
  static const double gigantic = 196; // el "días restantes" hero
  static const double mega = 140;
  static const double huge = 96;
  static const double giant = 72;
  static const double display = 48;
  static const double h1 = 32;
  static const double h2 = 24;
  static const double body = 14;
  static const double small = 12;
  static const double tiny = 10.5; // labels uppercase con tracking

  // Alturas de línea (multiplicadores).
  static const double tightLead = 0.85;
  static const double snug = 1.05;
}
