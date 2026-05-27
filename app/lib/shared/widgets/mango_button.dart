import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';
import '../../core/theme/mango_tokens.dart';

enum MangoButtonVariant { filled, outline }

/// Botón principal NOIR: pill, label uppercase con tracking, ícono opcional.
class MangoButton extends StatelessWidget {
  const MangoButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.variant = MangoButtonVariant.filled,
    this.height = 52,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final MangoButtonVariant variant;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bool filled = variant == MangoButtonVariant.filled;
    final Color fg = filled ? Colors.white : c.paper;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        boxShadow: filled
            ? [
                BoxShadow(
                  color: c.mango.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Material(
        color: filled ? c.mango : Colors.transparent,
        shape: StadiumBorder(
          side: filled ? BorderSide.none : BorderSide(color: c.hairlineStrong),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: SizedBox(
            height: height,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 10),
                ],
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontFamily: MangoFonts.ui,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra de emergencia: "Tuve un siniestro" (filled) + "SOS" (outline).
/// Siempre visible sobre el fold en la Home.
class EmergencyBar extends StatelessWidget {
  const EmergencyBar({super.key, this.onSiniestro, this.onAyuda});

  final VoidCallback? onSiniestro;
  final VoidCallback? onAyuda;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Expanded(
            flex: 14,
            child: MangoButton(
              label: 'Tuve un siniestro',
              icon: Icons.warning_amber_rounded,
              onTap: onSiniestro,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 10,
            child: MangoButton(
              label: 'SOS',
              icon: Icons.sos_rounded,
              variant: MangoButtonVariant.outline,
              onTap: onAyuda,
            ),
          ),
        ],
      ),
    );
  }
}
