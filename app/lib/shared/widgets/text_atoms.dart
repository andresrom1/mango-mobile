import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';
import '../../core/theme/mango_tokens.dart';
import '../../core/theme/mango_typography.dart';

/// Lockup de marca: `MANGO.` con el punto en color mango.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 22, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final base = TextStyle(
      fontFamily: MangoFonts.display,
      fontSize: size,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'MANGO', style: base.copyWith(color: color ?? c.paper)),
          TextSpan(text: '.', style: base.copyWith(color: c.mango)),
        ],
      ),
    );
  }
}

/// Overline / micro-label uppercase con tracking.
class Overline extends StatelessWidget {
  const Overline(this.text, {super.key, this.color, this.size = 10});

  final String text;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: MangoTextStyles.overline(color ?? context.colors.paperDim, size: size),
    );
  }
}

/// Línea monoespaciada para códigos, fechas y patentes.
class MonoLine extends StatelessWidget {
  const MonoLine(this.text, {super.key, this.dim = false, this.color, this.size = 13});

  final String text;
  final bool dim;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Text(
      text,
      style: MangoTextStyles.mono(color ?? (dim ? c.paperDim : c.paper), size: size),
    );
  }
}
