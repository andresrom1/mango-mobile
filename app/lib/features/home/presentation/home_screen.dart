import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../shared/widgets/widgets.dart';

/// Home — placeholder de Fase 0. El stack de cards de pólizas se construye en
/// la fase de Home. Por ahora muestra el chrome de marca + acceso al Style
/// Gallery para validar el design system. Se renderiza dentro del shell, por
/// eso no trae Scaffold propio.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const MangoLogo(height: 22),
                CircleIcon(icon: Icons.notifications_none_rounded, badge: true, onTap: () {}),
              ],
            ),
          ),
          EmergencyBar(onSiniestro: () {}, onAyuda: () {}),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Overline('Fase 0'),
                  const SizedBox(height: 8),
                  Text('Inicio', style: Theme.of(context).textTheme.displayMedium),
                  const SizedBox(height: 12),
                  Text(
                    'El stack de pólizas se implementa en la fase de Home.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: c.paperDim),
                  ),
                  const SizedBox(height: 24),
                  OutlinePill(
                    label: 'Ver Style Gallery',
                    dot: true,
                    size: PillSize.lg,
                    onTap: () => context.push('/style-gallery'),
                  ),
                ],
              ),
            ),
          ),
        ],
    );
  }
}
