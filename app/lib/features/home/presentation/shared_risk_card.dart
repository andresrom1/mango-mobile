import 'package:flutter/material.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../core/utils/mango_date.dart';
import '../../../shared/widgets/widgets.dart';
import '../domain/shared_risk.dart';

/// Card de riesgo compartido. Layout más simple que [PolicyCard] porque
/// el JSON trae menos datos (sin cuota ni coverage_detail) y porque
/// conceptualmente el usuario es solo conductor adicional.
class SharedRiskCard extends StatelessWidget {
  const SharedRiskCard({
    super.key,
    required this.risk,
    required this.expanded,
    required this.onToggle,
    this.onRemove,
  });

  final SharedRisk risk;
  final bool expanded;
  final VoidCallback onToggle;

  /// "Quitar vehículo": el invitado se desacopla de este vehículo compartido.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MangoCard(
      onTap: onToggle,
      expanded: expanded,
      header: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(risk.label,
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 6),
                Row(
                  children: [
                    MonoLine(spacedPatente(risk.patente), dim: true, size: 12),
                    const SizedBox(width: 10),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.paperFaint,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Titular: ${risk.titular}',
                      style: TextStyle(
                        color: c.paperDim,
                        fontSize: 12,
                      ),
                    ),
                  ],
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
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 1, color: c.hairline),
          const SizedBox(height: 14),
          Row(
            children: [
              if (risk.company != null)
                Expanded(child: FieldRow(label: 'Compañía', value: risk.company!)),
              if (risk.sumAsegurada != null) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: FieldRow(
                    label: 'Suma asegurada',
                    value: fmtArs(risk.sumAsegurada!),
                    accent: true,
                  ),
                ),
              ],
            ],
          ),
          if (risk.coverage != null) ...[
            const SizedBox(height: 14),
            FieldRow(label: 'Cobertura', value: risk.coverage!),
          ],
          if (risk.vigencia != null) ...[
            const SizedBox(height: 14),
            FieldRow(
              label: 'Vigencia',
              value: fmtDateDots(risk.vigencia!),
              mono: true,
            ),
          ],
          if (risk.pasDelTitular != null) ...[
            const SizedBox(height: 14),
            Container(height: 1, color: c.hairline),
            const SizedBox(height: 14),
            Text(
              'PAS del titular',
              style: TextStyle(
                color: c.paperDim,
                fontSize: 10.5,
                letterSpacing: 1.8,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              risk.pasDelTitular!.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
          if (onRemove != null) ...[
            const SizedBox(height: 16),
            Container(height: 1, color: c.hairline),
            InkWell(
              onTap: onRemove,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Icon(Icons.no_accounts_outlined,
                        size: 18, color: c.paperDim),
                    const SizedBox(width: 10),
                    Text(
                      'Quitar vehículo',
                      style: TextStyle(
                        fontFamily: MangoFonts.ui,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: c.paperDim,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
