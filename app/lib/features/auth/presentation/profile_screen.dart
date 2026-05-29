import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/hairline_header.dart';
import '../../../shared/widgets/mango_button.dart';
import '../../../shared/widgets/text_atoms.dart';
import '../application/auth_controller.dart';
import '../domain/auth_state.dart';

/// Perfil: datos del usuario (de Firebase) + estado de vinculación + logout.
/// Reemplaza el placeholder de Fase 0.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final auth = ref.watch(authControllerProvider);

    if (auth is! AuthAuthenticated) {
      // Defensivo: el router debería evitar este caso.
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HairlineHeader(overline: '01', label: 'Perfil'),
          const SizedBox(height: 24),
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: c.inkSoft,
                backgroundImage: auth.user.avatarUrl != null
                    ? NetworkImage(auth.user.avatarUrl!)
                    : null,
                child: auth.user.avatarUrl == null
                    ? Icon(Icons.person, color: c.paperDim)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      auth.user.name,
                      style: TextStyle(
                        fontFamily: MangoFonts.ui,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: c.paper,
                      ),
                    ),
                    if (auth.user.email != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        auth.user.email!,
                        style: TextStyle(
                          fontFamily: MangoFonts.ui,
                          fontSize: 13,
                          color: c.paperDim,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Icon(
                auth.linked ? Icons.check_circle_outline : Icons.error_outline,
                size: 16,
                color: auth.linked ? c.ok : c.warn,
              ),
              const SizedBox(width: 8),
              Overline(
                auth.linked ? 'Cuenta vinculada' : 'Sin vincular',
                color: auth.linked ? c.ok : c.warn,
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Overline('Configuración'),
          const SizedBox(height: 8),
          _SettingsRow(
            icon: Icons.bolt_rounded,
            label: 'Alertas',
            subtitle: 'Severidades y permiso de ubicación',
            onTap: () => context.push('/perfil/alertas'),
          ),
          const Spacer(),
          MangoButton(
            label: 'Cerrar sesión',
            variant: MangoButtonVariant.outline,
            onTap: () => ref.read(authControllerProvider.notifier).logout(),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Fila tappable de la sección Configuración del perfil.
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: c.mango),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: MangoFonts.ui,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: c.paper,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontFamily: MangoFonts.ui, fontSize: 12, color: c.paperDim),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 20, color: c.paperFaint),
          ],
        ),
      ),
    );
  }
}
