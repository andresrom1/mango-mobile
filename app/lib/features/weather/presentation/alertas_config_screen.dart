import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/hairline_header.dart';
import '../../../shared/widgets/mango_scaffold.dart';
import '../../../shared/widgets/text_atoms.dart';
import '../application/weather_permission_controller.dart';
import '../application/weather_prefs_controller.dart';
import '../domain/acp_payload.dart';
import 'weather_location_disclosure.dart';

/// Configuración de alertas meteo (feature 4.4). Vive en Perfil → Configuración
/// → Alertas. El usuario elige qué severidades del SMN disparan notificación y
/// concede el permiso de ubicación (el point-in-polygon corre on-device — el
/// GPS nunca sale del teléfono). Spec v2 §4.4.
class AlertasConfigScreen extends ConsumerStatefulWidget {
  const AlertasConfigScreen({super.key});

  @override
  ConsumerState<AlertasConfigScreen> createState() => _AlertasConfigScreenState();
}

class _AlertasConfigScreenState extends ConsumerState<AlertasConfigScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(weatherPermissionControllerProvider.notifier).refresh();
    }
  }

  // Orden descendente de gravedad — lo más serio arriba.
  static const _ordenMostrar = [
    AcpSeverity.extreme,
    AcpSeverity.severe,
    AcpSeverity.moderate,
    AcpSeverity.minor,
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final prefs = ref.watch(weatherPrefsControllerProvider);

    return MangoScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(Icons.arrow_back, color: c.paper),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          const SizedBox(height: 8),
          const HairlineHeader(overline: 'Configuración', label: 'Alertas'),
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
          const _PermissionSection(),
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
                    onChanged: (v) => _onToggle(s, v),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (Platform.isIOS) ...[
            const _IosLimitationBanner(),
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
      ),
    );
  }

  Future<void> _onToggle(AcpSeverity s, bool enabled) async {
    if (enabled &&
        ref.read(weatherPermissionControllerProvider).valueOrNull?.isUsable != true) {
      final accepted = await activateWeatherLocation(
        context,
        ref.read(weatherPermissionControllerProvider.notifier),
      );
      if (!accepted || !mounted) return;
    }
    await ref.read(weatherPrefsControllerProvider.notifier).toggle(s, enabled: enabled);
  }
}

/// Estado del permiso de ubicación + acción para concederlo / escalarlo.
class _PermissionSection extends ConsumerWidget {
  const _PermissionSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final perm = ref.watch(weatherPermissionControllerProvider);

    return perm.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (status) {
        if (status == WeatherLocationStatus.granted) {
          return Row(
            children: [
              Icon(Icons.check_circle_outline, size: 16, color: c.ok),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ubicación habilitada para las severidades seleccionadas.',
                  style: TextStyle(
                    fontFamily: MangoFonts.ui,
                    fontSize: 12,
                    color: c.paperDim,
                  ),
                ),
              ),
            ],
          );
        }

        final (titulo, detalle, botonLabel) = switch (status) {
          WeatherLocationStatus.serviceDisabled => (
            'Ubicación del sistema apagada',
            'Prendé el GPS del teléfono para poder recibir avisos.',
            'Abrir ajustes',
          ),
          WeatherLocationStatus.permanentlyDenied => (
            'Permiso de ubicación bloqueado',
            'Habilitá la ubicación desde los ajustes de la app para recibir avisos.',
            'Abrir ajustes',
          ),
          WeatherLocationStatus.whileInUseOnly => (
            'Permiso parcial',
            'Solo concediste ubicación con la app abierta. Para recibir avisos '
                'con la app cerrada, permití el acceso "todo el tiempo".',
            'Permitir todo el tiempo',
          ),
          WeatherLocationStatus.approximate => (
            'Ubicación aproximada',
            'Para recibir alertas geolocalizadas, elegí ubicación precisa en Ajustes.',
            'Abrir ajustes',
          ),
          _ => (
            'Permiso de ubicación requerido',
            'Necesitamos tu ubicación (solo on-device) para avisarte si una '
                'tormenta entra en tu zona.',
            'Activar alertas',
          ),
        };

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.inkSoft,
            border: Border.all(color: c.warn.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.location_off_outlined, size: 18, color: c.warn),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      titulo,
                      style: TextStyle(
                        fontFamily: MangoFonts.ui,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: c.paper,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                detalle,
                style: TextStyle(
                  fontFamily: MangoFonts.ui,
                  fontSize: 12,
                  height: 1.45,
                  color: c.paperDim,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () {
                    final notifier = ref.read(
                      weatherPermissionControllerProvider.notifier,
                    );
                    activateWeatherLocation(context, notifier);
                  },
                  style: TextButton.styleFrom(foregroundColor: c.mango),
                  child: Text(botonLabel),
                ),
              ),
            ],
          ),
        );
      },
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
            decoration: BoxDecoration(color: _color(c), shape: BoxShape.circle),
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
  const _IosLimitationBanner();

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
