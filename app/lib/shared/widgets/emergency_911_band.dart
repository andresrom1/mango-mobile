import 'package:flutter/material.dart';

import '../../core/theme/mango_tokens.dart';

/// Banda urgente para llamar al 911 — compartida por "Tuve un Siniestro"
/// (§4.2) y "Necesito Ayuda" (§4.3).
///
/// Fondo rojo emergencia sólido, título display grande, ícono SOS con anillo
/// pulsando y pill "911 →" en blanco. La idea es que se lea como "alarma" y no
/// como "una fila más". Usa un rojo dedicado ([emergencyRed]) y NO el token
/// `bad` (salmón), que está pensado para errores soft (snackbars de validación)
/// y no comunica suficiente urgencia para una emergencia real.
class Emergency911Band extends StatefulWidget {
  const Emergency911Band({
    super.key,
    required this.onTap,
    this.title = '¿Hay alguien herido?',
    this.subtitle = 'Llamá al 911 ahora',
  });

  /// Rojo de emergencia — más saturado y oscuro que `bad`.
  static const Color emergencyRed = Color(0xFFD92020);

  final Future<void> Function() onTap;
  final String title;
  final String subtitle;

  @override
  State<Emergency911Band> createState() => _Emergency911BandState();
}

class _Emergency911BandState extends State<Emergency911Band>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Material(
        color: Emergency911Band.emergencyRed,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                // Ícono SOS con pulse: anillo blanco que se expande y desvanece.
                SizedBox(
                  width: 52,
                  height: 52,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _pulse,
                        builder: (_, _) {
                          final t = _pulse.value;
                          return Container(
                            width: 36 + 18 * t,
                            height: 36 + 18 * t,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5 - 0.5 * t),
                                width: 2,
                              ),
                            ),
                          );
                        },
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.sos_rounded,
                          color: Emergency911Band.emergencyRed,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontFamily: MangoFonts.display,
                          fontSize: 26,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.6,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.subtitle,
                        style: TextStyle(
                          fontFamily: MangoFonts.ui,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.92),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
                // Pill "911 →" en blanco sobre el fondo rojo.
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  alignment: Alignment.center,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '911',
                        style: TextStyle(
                          fontFamily: MangoFonts.ui,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: Emergency911Band.emergencyRed,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: Emergency911Band.emergencyRed,
                      ),
                    ],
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
