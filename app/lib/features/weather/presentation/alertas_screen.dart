import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/hairline_header.dart';
import '../../../shared/widgets/text_atoms.dart';
import '../application/weather_prefs_controller.dart';
import '../domain/acp_payload.dart';

/// Pestaña Alertas (feature 4.4). Config de qué severidades del SMN disparan
/// notificación local. El point-in-polygon corre on-device; acá el usuario
/// solo elige el umbral de severidad. Spec v2 §4.4.
class AlertasScreen extends ConsumerWidget {
  const AlertasScreen({super.key});

  // Orden descendente de gravedad — lo más serio arriba.
  static const _ordenMostrar = [
    AcpSeverity.extreme,
    AcpSeverity.severe,
    AcpSeverity.moderate,
    AcpSeverity.minor,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final prefs = ref.watch(weatherPrefsControllerProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        const HairlineHeader(overline: '04', label: 'Alertas'),
        const SizedBox(height: 20),
        Text(
          'Avisos meteorológicos a corto plazo del Servicio Meteorológico '
          'Nacional. Te notificamos solo si tu ubicación está dentro del área '
          'del aviso — el GPS nunca sale de tu teléfono.',
          style: TextStyle(
            fontFamily: MangoFonts.ui,
            fontSize: 13,
            height: 1.5,
            color: c.paperDim,
          ),
        ),
        const SizedBox(height: 24),
        const Overline('Severidades que me avisan'),
        const SizedBox(height: 8),
        prefs.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text(
            'No se pudieron cargar las preferencias.',
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 13,
              color: c.bad,
            ),
          ),
          data: (map) => Column(
            children: [
              for (final s in _ordenMostrar)
                _SeverityTile(
                  severity: s,
                  enabled: map[s] ?? false,
                  onChanged: (v) => ref
                      .read(weatherPrefsControllerProvider.notifier)
                      .toggle(s, enabled: v),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (Platform.isIOS) ...[
          _IosLimitationBanner(),
          const SizedBox(height: 24),
        ],
        Text(
          'Datos meteorológicos: Servicio Meteorológico Nacional — '
          'Licencia CC BY 4.0',
          style: TextStyle(
            fontFamily: MangoFonts.ui,
            fontSize: 11,
            height: 1.4,
            color: c.paperFaint,
          ),
        ),
      ],
    );
  }
}

class _SeverityTile extends StatelessWidget {
  const _SeverityTile({
    required this.severity,
    required this.enabled,
    required this.onChanged,
  });

  final AcpSeverity severity;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: _color(c),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _label,
                  style: TextStyle(
                    fontFamily: MangoFonts.ui,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: c.paper,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _desc,
                  style: TextStyle(
                    fontFamily: MangoFonts.ui,
                    fontSize: 12,
                    color: c.paperDim,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: enabled,
            onChanged: onChanged,
            activeThumbColor: c.mango,
          ),
        ],
      ),
    );
  }

  Color _color(MangoColors c) => switch (severity) {
        AcpSeverity.extreme => c.bad,
        AcpSeverity.severe => c.mango,
        AcpSeverity.moderate => c.warn,
        AcpSeverity.minor => c.paperDim,
      };

  String get _label => switch (severity) {
        AcpSeverity.extreme => 'Extrema',
        AcpSeverity.severe => 'Severa',
        AcpSeverity.moderate => 'Moderada',
        AcpSeverity.minor => 'Menor',
      };

  String get _desc => switch (severity) {
        AcpSeverity.extreme => 'Peligro excepcional. Siempre recomendado.',
        AcpSeverity.severe => 'Tormentas fuertes, granizo, ráfagas.',
        AcpSeverity.moderate => 'Fenómenos de impacto medio.',
        AcpSeverity.minor => 'Avisos de bajo impacto. Puede ser ruidoso.',
      };
}

class _IosLimitationBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.inkSoft,
        border: Border.all(color: c.hairline),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: c.warn),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'En iPhone, el sistema operativo puede demorar o limitar la '
              'entrega de estos avisos en segundo plano. No reemplazan a las '
              'alertas oficiales del SMN.',
              style: TextStyle(
                fontFamily: MangoFonts.ui,
                fontSize: 12,
                height: 1.45,
                color: c.paperDim,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
