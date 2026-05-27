import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';
import '../../core/theme/mango_tokens.dart';

/// Par label/valor vertical. [mono] para datos (patentes/fechas), [large] para
/// destacar el valor, [accent] para pintarlo en mango.
class FieldRow extends StatelessWidget {
  const FieldRow({
    super.key,
    required this.label,
    required this.value,
    this.mono = false,
    this.accent = false,
    this.large = false,
  });

  final String label;
  final String value;
  final bool mono;
  final bool accent;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontFamily: MangoFonts.mono,
            fontSize: MangoType.tiny,
            color: c.paperDim,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontFamily: mono ? MangoFonts.mono : MangoFonts.ui,
            fontSize: large ? MangoType.h2 : MangoType.body,
            fontWeight: large ? FontWeight.w600 : FontWeight.w500,
            color: accent ? c.mango : c.paper,
            letterSpacing: mono ? 1 : 0,
          ),
        ),
      ],
    );
  }
}
