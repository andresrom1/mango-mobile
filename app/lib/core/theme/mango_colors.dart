import 'package:flutter/material.dart';

/// Paleta NOIR como [ThemeExtension]. Dark-first; light es una inversión.
///
/// Port de `PALETTE` + `flipForLight` de `mango-tokens.jsx`. Se accede con
/// `context.colors` (ver extensión al final del archivo).
@immutable
class MangoColors extends ThemeExtension<MangoColors> {
  const MangoColors({
    required this.ink,
    required this.inkSoft,
    required this.inkSofter,
    required this.paper,
    required this.paperDim,
    required this.paperFaint,
    required this.hairline,
    required this.hairlineStrong,
    required this.mango,
    required this.mangoSoft,
    required this.mangoDeep,
    required this.warn,
    required this.ok,
    required this.bad,
  });

  /// Fondo primario (dark) / texto (light).
  final Color ink;

  /// Superficie elevada.
  final Color inkSoft;

  /// Superficie oscura más suave.
  final Color inkSofter;

  /// Texto primario (dark) / fondo (light).
  final Color paper;

  /// Texto atenuado.
  final Color paperDim;

  /// Texto/separador muy tenue.
  final Color paperFaint;

  /// Hairline (separadores de 1px).
  final Color hairline;

  /// Hairline de mayor contraste (bordes de chips/botones outline).
  final Color hairlineStrong;

  /// Acento de marca.
  final Color mango;

  /// Acento secundario.
  final Color mangoSoft;

  /// Acento profundo (gradientes/pressed).
  final Color mangoDeep;

  /// Estado de advertencia.
  final Color warn;

  /// Estado de éxito / confirmación únicamente.
  final Color ok;

  /// Estado de error / negativo.
  final Color bad;

  /// Tema oscuro — el canónico.
  static const MangoColors dark = MangoColors(
    ink: Color(0xFF0A0908),
    inkSoft: Color(0xFF161412),
    inkSofter: Color(0xFF1F1B17),
    paper: Color(0xFFF2EFE9),
    paperDim: Color(0x8CF2EFE9), // 0.55
    paperFaint: Color(0x26F2EFE9), // 0.15
    hairline: Color(0x24F2EFE9), // 0.14
    hairlineStrong: Color(0x47F2EFE9), // 0.28
    mango: Color(0xFFFF6B00),
    mangoSoft: Color(0xFFFFA040),
    mangoDeep: Color(0xFFE84A1C),
    warn: Color(0xFFF0B82F),
    ok: Color(0xFF3CD6A1),
    bad: Color(0xFFF26B6B),
  );

  /// Tema claro — inversión de paper/ink, mismo acento.
  static const MangoColors light = MangoColors(
    ink: Color(0xFFF7F4EE),
    inkSoft: Color(0xFFEFEBE3),
    inkSofter: Color(0xFFE3DED4),
    paper: Color(0xFF16110D),
    paperDim: Color(0xA616110D), // 0.65
    paperFaint: Color(0x3316110D), // 0.2
    hairline: Color(0x2416110D), // 0.14
    hairlineStrong: Color(0x4D16110D), // 0.3
    mango: Color(0xFFFF6B00),
    mangoSoft: Color(0xFFFFA040),
    mangoDeep: Color(0xFFE84A1C),
    warn: Color(0xFFF0B82F),
    ok: Color(0xFF3CD6A1),
    bad: Color(0xFFF26B6B),
  );

  @override
  MangoColors copyWith({
    Color? ink,
    Color? inkSoft,
    Color? inkSofter,
    Color? paper,
    Color? paperDim,
    Color? paperFaint,
    Color? hairline,
    Color? hairlineStrong,
    Color? mango,
    Color? mangoSoft,
    Color? mangoDeep,
    Color? warn,
    Color? ok,
    Color? bad,
  }) {
    return MangoColors(
      ink: ink ?? this.ink,
      inkSoft: inkSoft ?? this.inkSoft,
      inkSofter: inkSofter ?? this.inkSofter,
      paper: paper ?? this.paper,
      paperDim: paperDim ?? this.paperDim,
      paperFaint: paperFaint ?? this.paperFaint,
      hairline: hairline ?? this.hairline,
      hairlineStrong: hairlineStrong ?? this.hairlineStrong,
      mango: mango ?? this.mango,
      mangoSoft: mangoSoft ?? this.mangoSoft,
      mangoDeep: mangoDeep ?? this.mangoDeep,
      warn: warn ?? this.warn,
      ok: ok ?? this.ok,
      bad: bad ?? this.bad,
    );
  }

  @override
  MangoColors lerp(ThemeExtension<MangoColors>? other, double t) {
    if (other is! MangoColors) return this;
    return MangoColors(
      ink: Color.lerp(ink, other.ink, t)!,
      inkSoft: Color.lerp(inkSoft, other.inkSoft, t)!,
      inkSofter: Color.lerp(inkSofter, other.inkSofter, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      paperDim: Color.lerp(paperDim, other.paperDim, t)!,
      paperFaint: Color.lerp(paperFaint, other.paperFaint, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      hairlineStrong: Color.lerp(hairlineStrong, other.hairlineStrong, t)!,
      mango: Color.lerp(mango, other.mango, t)!,
      mangoSoft: Color.lerp(mangoSoft, other.mangoSoft, t)!,
      mangoDeep: Color.lerp(mangoDeep, other.mangoDeep, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      ok: Color.lerp(ok, other.ok, t)!,
      bad: Color.lerp(bad, other.bad, t)!,
    );
  }
}

/// Acceso ergonómico a la paleta: `context.colors.mango`.
extension MangoColorsX on BuildContext {
  MangoColors get colors => Theme.of(this).extension<MangoColors>()!;
}
