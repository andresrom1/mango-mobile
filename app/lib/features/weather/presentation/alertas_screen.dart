import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/hairline_header.dart';
import '../application/acp_history_controller.dart';
import '../application/weather_permission_controller.dart';
import 'weather_location_disclosure.dart';
import '../data/acp_history_store.dart';
import '../domain/acp_payload.dart';

/// Pestaña Alertas (feature 4.4). Muestra los avisos meteorológicos que
/// dispararon en este device (point-in-polygon dentro de tu zona). La config de
/// severidades y permisos vive en Perfil → Configuración → Alertas. Spec v2 §4.4.
class AlertasScreen extends ConsumerStatefulWidget {
  const AlertasScreen({super.key});

  @override
  ConsumerState<AlertasScreen> createState() => _AlertasScreenState();
}

class _AlertasScreenState extends ConsumerState<AlertasScreen>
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
    // Un aviso puede haber llegado con la app en background (otro isolate
    // escribió el historial). Al volver, releemos.
    if (state == AppLifecycleState.resumed) {
      ref.read(acpHistoryControllerProvider.notifier).refresh();
      ref.read(weatherPermissionControllerProvider.notifier).refresh();
    }
  }

  Future<void> _confirmClear() async {
    final c = context.colors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.inkSoft,
        title: Text(
          'Limpiar historial',
          style: TextStyle(fontFamily: MangoFonts.ui, color: c.paper),
        ),
        content: Text(
          'Se van a borrar todos los avisos recibidos. Esto no afecta avisos futuros.',
          style: TextStyle(fontFamily: MangoFonts.ui, fontSize: 13, color: c.paperDim),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancelar', style: TextStyle(color: c.paperDim)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Limpiar', style: TextStyle(color: c.bad)),
          ),
        ],
      ),
    );
    if (ok ?? false) {
      await ref.read(acpHistoryControllerProvider.notifier).clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final history = ref.watch(acpHistoryControllerProvider);
    final perm = ref.watch(weatherPermissionControllerProvider).valueOrNull;

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(acpHistoryControllerProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          const HairlineHeader(overline: '04', label: 'Alertas'),
          const SizedBox(height: 20),
          if (perm != null && !perm.isUsable) ...[
            const _PermissionCta(),
            const SizedBox(height: 20),
          ],
          history.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                'No se pudo cargar el historial de avisos.',
                style: TextStyle(fontFamily: MangoFonts.ui, fontSize: 13, color: c.bad),
              ),
            ),
            data: (entries) => entries.isEmpty
                ? const _EmptyState()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _confirmClear,
                          icon: Icon(Icons.delete_outline, size: 16, color: c.paperDim),
                          label: Text(
                            'Limpiar',
                            style: TextStyle(
                              fontFamily: MangoFonts.ui,
                              fontSize: 13,
                              color: c.paperDim,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      for (final e in entries) _AvisoCard(entry: e),
                    ],
                  ),
          ),
          const SizedBox(height: 24),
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
}

/// Banner que invita a dar el permiso de ubicación cuando falta.
class _PermissionCta extends ConsumerWidget {
  const _PermissionCta();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.inkSoft,
        border: Border.all(color: c.warn.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.location_off_outlined, size: 18, color: c.warn),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dá permisos de ubicación para recibir alertas',
                  style: TextStyle(
                    fontFamily: MangoFonts.ui,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.paper,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sin tu ubicación no podemos saber si una tormenta entra en tu '
                  'zona. El GPS nunca sale de tu teléfono.',
                  style: TextStyle(fontFamily: MangoFonts.ui, fontSize: 12, height: 1.45, color: c.paperDim),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => activateWeatherLocation(
                      context,
                      ref.read(weatherPermissionControllerProvider.notifier),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: c.mango,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                    ),
                    child: const Text('Dar permiso'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.bolt_outlined, size: 40, color: c.paperFaint),
          const SizedBox(height: 16),
          Text(
            'Todavía no recibiste avisos en tu zona',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: c.paperDim,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Cuando el SMN emita un aviso que afecte tu ubicación, va a aparecer acá.',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: MangoFonts.ui, fontSize: 12, height: 1.5, color: c.paperFaint),
          ),
        ],
      ),
    );
  }
}

/// Card definitiva de un aviso del historial. Acento de color por severidad a
/// la izquierda, chip de severidad, evento, zona (mono) e instrucción.
class _AvisoCard extends StatelessWidget {
  const _AvisoCard({required this.entry});

  final AcpHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final acp = entry.acp;
    final vencido = acp.isExpired();
    final accent = _color(c, acp.severity);
    final tituloColor = vencido ? c.paperDim : c.paper;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: c.inkSoft,
        border: Border.all(color: c.hairline),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Acento vertical de severidad.
            Container(width: 4, color: vencido ? c.hairline : accent),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _SeverityChip(severity: acp.severity, color: accent, muted: vencido),
                        const Spacer(),
                        Text(
                          _relativo(entry.firedAt),
                          style: TextStyle(fontFamily: MangoFonts.mono, fontSize: 10, color: c.paperFaint),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Evento del SMN (incluye el nivel, p. ej. "... - AVISO NARANJA").
                    Text(
                      acp.event,
                      style: TextStyle(
                        fontFamily: MangoFonts.ui,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        color: tituloColor,
                      ),
                    ),
                    if (acp.areaDescOrdered.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        acp.areaDescOrdered,
                        style: TextStyle(
                          fontFamily: MangoFonts.mono,
                          fontSize: 11,
                          letterSpacing: 0.2,
                          color: c.paperDim,
                        ),
                      ),
                    ],
                    // Instrucción solo si el SMN la trae (no el placeholder "---").
                    if (acp.hasInstruction) ...[
                      const SizedBox(height: 10),
                      Text(
                        acp.instructionText,
                        style: TextStyle(
                          fontFamily: MangoFonts.ui,
                          fontSize: 13,
                          height: 1.5,
                          color: vencido ? c.paperFaint : c.paperDim,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    // Vigencia real del aviso (cap:expires).
                    Row(
                      children: [
                        Icon(
                          vencido ? Icons.history_toggle_off : Icons.schedule,
                          size: 13,
                          color: c.paperFaint,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _vigencia(acp.expiresAt, vencido),
                          style: TextStyle(
                            fontFamily: MangoFonts.mono,
                            fontSize: 10,
                            letterSpacing: 0.2,
                            color: c.paperFaint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _color(MangoColors c, AcpSeverity s) => switch (s) {
        AcpSeverity.extreme => c.bad,
        AcpSeverity.severe => c.mango,
        AcpSeverity.moderate => c.warn,
        AcpSeverity.minor => c.paperDim,
      };

  /// Tiempo relativo simple en español rioplatense (cuándo se recibió).
  String _relativo(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'Recién';
    if (d.inMinutes < 60) return 'Hace ${d.inMinutes} min';
    if (d.inHours < 24) return 'Hace ${d.inHours} h';
    if (d.inDays == 1) return 'Ayer';
    return 'Hace ${d.inDays} días';
  }

  /// Vigencia a partir del `cap:expires` real del SMN.
  String _vigencia(DateTime expires, bool vencido) {
    final l = expires.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    final hora = '${two(l.hour)}:${two(l.minute)}';
    return vencido
        ? 'Venció ${two(l.day)}/${two(l.month)} $hora'
        : 'Vigente hasta las $hora';
  }
}

/// Chip de severidad: relleno tenue + texto en el color de la severidad.
class _SeverityChip extends StatelessWidget {
  const _SeverityChip({
    required this.severity,
    required this.color,
    required this.muted,
  });

  final AcpSeverity severity;
  final Color color;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final base = muted ? c.paperFaint : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: base.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        _label.toUpperCase(),
        style: TextStyle(
          fontFamily: MangoFonts.mono,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: base,
        ),
      ),
    );
  }

  String get _label => switch (severity) {
        AcpSeverity.extreme => 'Extrema',
        AcpSeverity.severe => 'Severa',
        AcpSeverity.moderate => 'Moderada',
        AcpSeverity.minor => 'Menor',
      };
}
