import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';

/// Ícono minimal dentro de un círculo hairline (o relleno en mango).
class CircleIcon extends StatelessWidget {
  const CircleIcon({
    super.key,
    required this.icon,
    this.size = 36,
    this.filled = false,
    this.onTap,
    this.badge = false,
  });

  final IconData icon;
  final double size;
  final bool filled;
  final VoidCallback? onTap;

  /// Punto de notificación en la esquina superior derecha.
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final Color fg = filled ? Colors.white : c.paper;

    Widget content = Icon(icon, size: size * 0.48, color: fg);
    if (badge) {
      content = Stack(
        clipBehavior: Clip.none,
        children: [
          content,
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(shape: BoxShape.circle, color: c.mango),
            ),
          ),
        ],
      );
    }

    return Material(
      color: filled ? c.mango : Colors.transparent,
      shape: CircleBorder(
        side: filled ? BorderSide.none : BorderSide(color: c.hairlineStrong),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(child: content),
        ),
      ),
    );
  }
}
