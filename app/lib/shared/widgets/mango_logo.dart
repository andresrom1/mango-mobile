import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Logo de marca (lockup fruta + wordmark). Theme-aware: usa la variante dark
/// (texto claro) en tema oscuro y la light (texto oscuro) en tema claro.
/// Los SVG son autocontenidos (texto convertido a paths) → no dependen de fuentes.
class MangoLogo extends StatelessWidget {
  const MangoLogo({super.key, this.height, this.width});

  /// Alto del lockup; el ancho se deriva del viewBox (~3:1) si no se da [width].
  final double? height;

  /// Ancho del lockup; el alto se deriva del viewBox si no se da [height].
  /// Útil para que el logo ocupe el ancho disponible (ej. splash).
  final double? width;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final String asset =
        dark ? 'assets/brand/mango-logo-dark.svg' : 'assets/brand/mango-logo-light.svg';
    // Default histórico de 24 de alto solo si no se especifica ninguna dimensión.
    final double? h = (height == null && width == null) ? 24 : height;
    return SvgPicture.asset(asset,
        height: h, width: width, semanticsLabel: 'MANGO');
  }
}

/// Isotipo: solo la fruta (sin wordmark), para espacios chicos. Cuadrado.
class MangoMark extends StatelessWidget {
  const MangoMark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final String asset =
        dark ? 'assets/brand/mango-mark-dark.svg' : 'assets/brand/mango-mark-light.svg';
    return SvgPicture.asset(asset, height: size, width: size, semanticsLabel: 'MANGO');
  }
}
