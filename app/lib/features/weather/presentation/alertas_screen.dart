import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/hairline_header.dart';
import '../application/acp_history_controller.dart';
import '../application/weather_permission_controller.dart';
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
                    children: [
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
                    onPressed: () =>
                        ref.read(weatherPermissionControllerProvider.notifier).request(),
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

/// Card de un aviso del historial.
class _AvisoCard extends StatelessWidget {
  const _AvisoCard({required this.entry});

  final AcpHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final acp = entry.acp;
    final vencido = acp.isExpired();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.inkSoft,
        border: Border.all(color: c.hairline),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: _color(c, acp.severity), shape: BoxShape.circle),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  acp.event,
                  style: TextStyle(
                    fontFamily: MangoFonts.ui,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: c.paper,
                  ),
                ),
              ),
              if (vencido) ...[
                const SizedBox(width: 8),
                _Badge(label: 'Vencido', color: c.paperFaint),
              ],
            ],
          ),
          if (acp.areaDesc.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              acp.areaDesc,
              style: TextStyle(fontFamily: MangoFonts.ui, fontSize: 12, color: c.paperDim),
            ),
          ],
          if (acp.instruction.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              acp.instruction,
              style: TextStyle(fontFamily: MangoFonts.ui, fontSize: 13, height: 1.45, color: c.paper),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            _relativo(entry.firedAt),
            style: TextStyle(fontFamily: MangoFonts.mono, fontSize: 11, color: c.paperFaint),
          ),
        ],
      ),
    );
  }

  Color _color(MangoColors c, AcpSeverity s) => switch (s) {
        AcpSeverity.extreme => c.bad,
        AcpSeverity.severe => c.mango,
        AcpSeverity.moderate => c.warn,
        AcpSeverity.minor => c.paperDim,
      };

  /// Tiempo relativo simple en español rioplatense.
  String _relativo(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'Recién';
    if (d.inMinutes < 60) return 'Hace ${d.inMinutes} min';
    if (d.inHours < 24) return 'Hace ${d.inHours} h';
    if (d.inDays == 1) return 'Ayer';
    return 'Hace ${d.inDays} días';
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontFamily: MangoFonts.mono, fontSize: 10, color: color),
      ),
    );
  }
}
