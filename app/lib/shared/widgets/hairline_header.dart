import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';
import '../../core/theme/mango_tokens.dart';

/// Encabezado de sección: hairline superior + overline opcional + label
/// uppercase + contador opcional + acción a la derecha.
class HairlineHeader extends StatelessWidget {
  const HairlineHeader({
    super.key,
    this.overline,
    required this.label,
    this.count,
    this.action,
  });

  final String? overline;
  final String label;
  final int? count;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (overline != null) ...[
            Text(
              overline!.toUpperCase(),
              style: TextStyle(
                fontFamily: MangoFonts.mono,
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: c.paperDim,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: c.paper,
              letterSpacing: 2.2,
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 8),
            Text(
              '· ${count!.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontFamily: MangoFonts.mono,
                fontSize: 10,
                color: c.paperDim,
                letterSpacing: 1.4,
              ),
            ),
          ],
          const Spacer(),
          ?action,
        ],
      ),
    );
  }
}
