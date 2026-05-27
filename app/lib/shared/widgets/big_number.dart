import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';
import '../../core/theme/mango_tokens.dart';
import '../../core/theme/mango_typography.dart';

enum BigNumberSize { hero, mega, huge, giant }

/// Número hero gigante en Playfair (ej. "días restantes"). [unit] se alinea
/// a la base, atenuada y opcionalmente en itálica.
class BigNumber extends StatelessWidget {
  const BigNumber({
    super.key,
    required this.value,
    this.unit,
    this.accent = false,
    this.size = BigNumberSize.hero,
    this.italicUnit = false,
  });

  final String value;
  final String? unit;
  final bool accent;
  final BigNumberSize size;
  final bool italicUnit;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final double fs = switch (size) {
      BigNumberSize.hero => MangoType.gigantic,
      BigNumberSize.mega => MangoType.mega,
      BigNumberSize.huge => MangoType.huge,
      BigNumberSize.giant => MangoType.giant,
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(value, style: MangoTextStyles.hero(accent ? c.mango : c.paper, size: fs)),
        if (unit != null) ...[
          const SizedBox(width: 8),
          Padding(
            padding: EdgeInsets.only(bottom: fs * 0.12),
            child: Text(
              unit!,
              style: TextStyle(
                fontFamily: MangoFonts.display,
                fontWeight: FontWeight.w400,
                fontStyle: italicUnit ? FontStyle.italic : FontStyle.normal,
                fontSize: fs * 0.18,
                color: c.paperDim,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
