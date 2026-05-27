import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';
import '../../core/theme/mango_tokens.dart';

enum PillSize { sm, md, lg }

/// Chip con texto: outline por defecto, [filled] para el estado activo.
/// [dot] agrega un punto de acento a la izquierda.
class OutlinePill extends StatelessWidget {
  const OutlinePill({
    super.key,
    required this.label,
    this.filled = false,
    this.dot = false,
    this.onTap,
    this.size = PillSize.md,
  });

  final String label;
  final bool filled;
  final bool dot;
  final VoidCallback? onTap;
  final PillSize size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (height, fontSize, padX) = switch (size) {
      PillSize.sm => (26.0, 10.5, 12.0),
      PillSize.md => (32.0, 11.5, 14.0),
      PillSize.lg => (42.0, 13.0, 18.0),
    };
    final Color fg = filled ? Colors.white : c.paper;

    return Material(
      color: filled ? c.mango : Colors.transparent,
      shape: StadiumBorder(
        side: filled ? BorderSide.none : BorderSide(color: c.hairlineStrong),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Container(
          height: height,
          padding: EdgeInsets.symmetric(horizontal: padX),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dot) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled ? Colors.white : c.mango,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontFamily: MangoFonts.ui,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
