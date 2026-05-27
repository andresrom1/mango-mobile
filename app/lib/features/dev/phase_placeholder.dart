import 'package:flutter/material.dart';

import '../../core/theme/mango_colors.dart';
import '../../shared/widgets/widgets.dart';

/// Placeholder de pantalla para features aún no implementadas (Fase 0).
/// Se reemplaza por la pantalla real cuando arranca la fase correspondiente.
/// Se renderiza dentro del shell, por eso no trae Scaffold propio.
class PhasePlaceholder extends StatelessWidget {
  const PhasePlaceholder({super.key, required this.title, required this.phase});

  final String title;
  final String phase;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Overline(phase, color: c.mango),
          const SizedBox(height: 8),
          Text(title, style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 12),
          Text(
            'En construcción.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: c.paperDim),
          ),
        ],
      ),
    );
  }
}
