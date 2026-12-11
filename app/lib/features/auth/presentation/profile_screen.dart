import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../shared/widgets/hairline_header.dart';
import '../../../shared/widgets/mango_button.dart';
import '../../../shared/widgets/mango_scaffold.dart';
import '../../../shared/widgets/text_atoms.dart';
import '../../home/presentation/share_mango_card.dart';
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
      return const MangoScaffold(body: SizedBox.shrink());
    }

    return MangoScaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Perfil salió del bottom nav: es una pantalla full pusheada, así
            // que lleva su propio control para volver.
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => context.pop(),
                icon: Icon(Icons.arrow_back, color: c.paper),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),
            const SizedBox(height: 12),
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
          const Overline('Configuración'),
          const SizedBox(height: 8),
            _SettingsRow(
              icon: Icons.bolt_rounded,
              label: 'Alertas',
              subtitle: 'Severidades y permiso de ubicación',
              onTap: () => context.push('/perfil/alertas'),
            ),
            _SettingsRow(
              icon: Icons.privacy_tip_outlined,
              label: 'Política de privacidad',
              subtitle: 'Cómo usa Mango tus datos',
              onTap: () async {
                final opened = await launchUrl(
                  Uri.https('mangobroker.com.ar', '/privacy'),
                  mode: LaunchMode.externalApplication,
                );
                if (!opened && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No pudimos abrir la política de privacidad.')),
                  );
                }
              },
            ),
            _SettingsRow(
              icon: Icons.contacts_outlined,
              label: 'Contactos de emergencia',
              subtitle: 'Tus contactos de confianza para "Necesito Ayuda"',
              onTap: () => context.push('/ayuda/contactos'),
            ),
            _ThemeToggleRow(
              isDark: ref.watch(appThemeModeProvider) == ThemeMode.dark,
              onChanged: (_) =>
                  ref.read(appThemeModeProvider.notifier).toggle(),
            ),
            const Spacer(),
            MangoButton(
              label: 'Compartir',
              icon: Icons.share_rounded,
              variant: MangoButtonVariant.outline,
              onTap: ShareMangoCard.share,
            ),
            const SizedBox(height: 12),
            MangoButton(
              label: 'Cerrar sesión',
              variant: MangoButtonVariant.outline,
              onTap: () => ref.read(authControllerProvider.notifier).logout(),
            ),
            const SizedBox(height: 16),
            // Baja de la cuenta: discreta, en texto y no en botón, para que no
            // compita con "Cerrar sesión" ni se toque sin querer. La pantalla
            // que abre es la que explica y la que pide el gesto de confirmación.
            Center(
              child: TextButton(
                onPressed: () => context.push('/perfil/eliminar-cuenta'),
                child: Text(
                  'Eliminar mi cuenta',
                  style: TextStyle(
                    fontFamily: MangoFonts.ui,
                    fontSize: 13,
                    color: c.bad,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Fila de la sección Configuración con un switch (tema claro/oscuro).
class _ThemeToggleRow extends StatelessWidget {
  const _ThemeToggleRow({required this.isDark, required this.onChanged});

  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(
            isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            size: 20,
            color: c.mango,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tema',
                  style: TextStyle(
                    fontFamily: MangoFonts.ui,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: c.paper,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isDark ? 'Oscuro' : 'Claro',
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
            value: isDark,
            onChanged: onChanged,
            activeThumbColor: c.mango,
          ),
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
