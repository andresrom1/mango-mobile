import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/mango_colors.dart';
import '../../core/theme/mango_tokens.dart';
import '../../core/theme/mango_typography.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../core/utils/mango_date.dart';
import '../../shared/widgets/widgets.dart';

/// Vitrina del design system NOIR. Herramienta de desarrollo (Fase 0):
/// permite ver tokens, tipografía y widgets base, y alternar dark/light.
class StyleGalleryScreen extends ConsumerWidget {
  const StyleGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final mode = ref.watch(appThemeModeProvider);

    return MangoScaffold(
      body: Column(
        children: [
          _Top(
            mode: mode,
            onToggle: () => ref.read(appThemeModeProvider.notifier).toggle(),
            onBack: () => context.pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 40),
              children: [
                const _Section('Marca'),
                const Row(
                  children: [
                    MangoLogo(height: 44),
                    SizedBox(width: 20),
                    MangoMark(size: 44),
                  ],
                ),
                const SizedBox(height: 24),

                _Section('Paleta'),
                _Swatches(c),
                const SizedBox(height: 24),

                _Section('Escala tipográfica'),
                Text('Playfair 48', style: Theme.of(context).textTheme.displayMedium),
                Text('Título 32', style: Theme.of(context).textTheme.displaySmall),
                Text('Headline 24', style: Theme.of(context).textTheme.headlineMedium),
                Text('Body 14 · DM Sans', style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 8),
                const Overline('Overline · tracking'),
                const SizedBox(height: 4),
                MonoLine(spacedPatente('AE  428  LM'), size: 14),
                const SizedBox(height: 24),

                _Section('Número hero'),
                const BigNumber(value: '47', unit: 'días', accent: true, size: BigNumberSize.giant, italicUnit: true),
                const SizedBox(height: 24),

                const HairlineHeader(overline: 'AR', label: 'Pólizas', count: 2),
                const SizedBox(height: 16),

                _Section('Field rows'),
                Row(
                  children: [
                    const Expanded(child: FieldRow(label: 'Patente', value: 'AE 428 LM', mono: true)),
                    Expanded(child: FieldRow(label: 'Vence', value: fmtDateDots(_demoDate), mono: true, accent: true)),
                  ],
                ),
                const SizedBox(height: 24),

                _Section('Pills'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinePill(label: 'Outline', onTap: () {}),
                    OutlinePill(label: 'Filled', filled: true, onTap: () {}),
                    OutlinePill(label: 'Con dot', dot: true, onTap: () {}),
                    OutlinePill(label: 'Small', size: PillSize.sm, onTap: () {}),
                  ],
                ),
                const SizedBox(height: 24),

                _Section('Circle icons'),
                Row(
                  children: [
                    CircleIcon(icon: Icons.phone_rounded, onTap: () {}),
                    const SizedBox(width: 12),
                    CircleIcon(icon: Icons.chat_rounded, filled: true, onTap: () {}),
                    const SizedBox(width: 12),
                    CircleIcon(icon: Icons.notifications_none_rounded, badge: true, onTap: () {}),
                  ],
                ),
                const SizedBox(height: 24),

                _Section('Botones'),
                MangoButton(label: 'Llamar a mi PAS', icon: Icons.phone_rounded, onTap: () {}),
                const SizedBox(height: 10),
                MangoButton(label: 'WhatsApp', icon: Icons.chat_rounded, variant: MangoButtonVariant.outline, onTap: () {}),
                const SizedBox(height: 24),

                _Section('Emergency bar'),
                EmergencyBar(onSiniestro: () {}, onAyuda: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final DateTime _demoDate = DateTime(2026, 12, 15);

class _Top extends StatelessWidget {
  const _Top({required this.mode, required this.onToggle, required this.onBack});

  final ThemeMode mode;
  final VoidCallback onToggle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bool dark = mode == ThemeMode.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          CircleIcon(icon: Icons.arrow_back_rounded, onTap: onBack),
          const Spacer(),
          Text(
            'STYLE GALLERY',
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.2,
              color: c.paper,
            ),
          ),
          const Spacer(),
          CircleIcon(
            icon: dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            onTap: onToggle,
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Overline(title, color: context.colors.mango),
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches(this.c);
  final MangoColors c;

  @override
  Widget build(BuildContext context) {
    final swatches = <(String, Color)>[
      ('ink', c.ink),
      ('inkSoft', c.inkSoft),
      ('paper', c.paper),
      ('mango', c.mango),
      ('mangoSoft', c.mangoSoft),
      ('ok', c.ok),
      ('warn', c.warn),
      ('bad', c.bad),
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final (name, color) in swatches)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.hairline),
                ),
              ),
              const SizedBox(height: 4),
              Text(name, style: MangoTextStyles.mono(c.paperDim, size: 9)),
            ],
          ),
      ],
    );
  }
}
