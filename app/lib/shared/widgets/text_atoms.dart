import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';
import '../../core/theme/mango_typography.dart';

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
