import 'package:flutter/material.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../core/utils/mango_date.dart';
import '../../../shared/widgets/widgets.dart';
import '../domain/poliza.dart';

/// Card de póliza propia, colapsable. El header muestra label + patente +
/// chevron; el body, los detalles de cobertura/suma/cuota/vigencia.
class PolicyCard extends StatelessWidget {
  const PolicyCard({
    super.key,
    required this.poliza,
    required this.expanded,
    required this.onToggle,
    this.onShareVehicle,
    this.highlight = false,
  });

  final Poliza poliza;
  final bool expanded;
  final VoidCallback onToggle;

  /// Abre la gestión de "Personas con acceso" (Vehículo Compartido).
  final VoidCallback? onShareVehicle;

  /// La primera card del stack se destaca con borde mango (spec v2 §3).
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return MangoCard(
      onTap: onToggle,
      accentBorder: highlight,
      expanded: expanded,
      header: _Header(poliza: poliza, expanded: expanded),
      body: _Body(poliza: poliza, onShareVehicle: onShareVehicle),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.poliza, required this.expanded});

  final Poliza poliza;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                poliza.label,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              MonoLine(
                spacedPatente(poliza.patente),
                dim: true,
                size: 12,
              ),
            ],
          ),
        ),
        AnimatedRotation(
          turns: expanded ? 0.5 : 0,
          duration: const Duration(milliseconds: 220),
          child: Icon(Icons.expand_more_rounded, color: c.paperDim, size: 22),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.poliza, this.onShareVehicle});

  final Poliza poliza;
  final VoidCallback? onShareVehicle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: 1, color: c.hairline),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: FieldRow(label: 'Compañía', value: poliza.company)),
            const SizedBox(width: 12),
            Expanded(
              child: FieldRow(
                label: 'Suma asegurada',
                value: fmtArs(poliza.sumAsegurada),
                accent: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        FieldRow(
          label: 'Cobertura',
          value: '${poliza.coverage} · ${poliza.coverageDetail}',
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: FieldRow(
                label: 'Cuota',
                value: fmtArs(poliza.cuota),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FieldRow(
                label: 'Vence cuota',
                value: poliza.cuotaDue == null
                    ? '—'
                    : fmtDateDots(poliza.cuotaDue!),
                mono: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FieldRow(
                label: 'Vigencia',
                value: fmtDateDots(poliza.vigencia),
                mono: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'Póliza ${poliza.numero}',
          style: TextStyle(
            fontFamily: MangoFonts.mono,
            fontSize: 10.5,
            color: c.paperFaint,
            letterSpacing: 1.4,
          ),
        ),
        if (onShareVehicle != null) ...[
          const SizedBox(height: 16),
          Container(height: 1, color: c.hairline),
          _ShareVehicleAction(onTap: onShareVehicle!),
        ],
      ],
    );
  }
}

/// Fila de acción al pie de la card: abre "Personas con acceso" del vehículo.
class _ShareVehicleAction extends StatelessWidget {
  const _ShareVehicleAction({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(Icons.group_add_outlined, size: 18, color: c.mango),
            const SizedBox(width: 10),
            Text(
              'Compartir vehículo',
              style: TextStyle(
                fontFamily: MangoFonts.ui,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: c.paper,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.paperDim),
          ],
        ),
      ),
    );
  }
}
