import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/widgets.dart';
import '../application/claim_controller.dart';
import '../application/claim_state.dart';
import 'widgets/confirm_swipe.dart';

/// "Tuve un Siniestro" — spec v2 §4.2.
///
/// Botón global del bottom nav, no contextual a una póliza específica. Dos
/// estados: A (antes de avisar) con swipe + B (post-aviso, lock 48hs) sin
/// swipe. La llamada `tel:` nunca es automática — siempre CTA explícita.
class ClaimScreen extends ConsumerStatefulWidget {
  const ClaimScreen({super.key});

  @override
  ConsumerState<ClaimScreen> createState() => _ClaimScreenState();
}

class _ClaimScreenState extends ConsumerState<ClaimScreen>
    with WidgetsBindingObserver {
  /// Instrucciones de los primeros minutos — copy literal del spec v2 §4.2.
  /// No se editan sin actualizar la spec primero.
  static const List<({String n, String text})> _steps = [
    (n: '01', text: 'Si hay alguna persona herida, llamá al 911'),
    (n: '02', text: 'Dentro de lo posible, no muevas los vehículos'),
    (
      n: '03',
      text:
          'Sacá fotos de los daños, la escena, frenadas y marcas en el pavimento',
    ),
    (
      n: '04',
      text:
          'Pedile DNI, autorización para circular y datos del seguro al tercero',
    ),
    (
      n: '05',
      text:
          'No firmes nada en el lugar. Tenés 72hs para hacer la denuncia con tu Productor',
    ),
  ];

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
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    // Si la app vuelve al foreground después de >48hs, el lock pudo expirar.
    if (lifecycle == AppLifecycleState.resumed) {
      ref.read(claimControllerProvider.notifier).refresh();
    }
  }

  Future<void> _call911() async {
    await launchUrl(Uri(scheme: 'tel', path: '911'));
  }

  Future<void> _callPas(String phone) async {
    await launchUrl(Uri(scheme: 'tel', path: phone));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final async = ref.watch(claimControllerProvider);

    // Mostramos snackbar si hubo error en el último intento.
    ref.listen<AsyncValue<ClaimState>>(claimControllerProvider, (_, next) {
      final s = next.valueOrNull;
      if (s is ClaimInitial && s.lastError != null) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(s.lastError!)));
      }
    });

    return async.when(
      loading: () => Center(
        child: CircularProgressIndicator(color: c.mango, strokeWidth: 2),
      ),
      error: (_, _) => const _ErrorState(),
      data: (state) => _ClaimBody(
        state: state,
        steps: _steps,
        onCall911: _call911,
        onCallPas: _callPas,
        onSubmit: () =>
            ref.read(claimControllerProvider.notifier).submit(),
      ),
    );
  }
}

class _ClaimBody extends StatelessWidget {
  const _ClaimBody({
    required this.state,
    required this.steps,
    required this.onCall911,
    required this.onCallPas,
    required this.onSubmit,
  });

  final ClaimState state;
  final List<({String n, String text})> steps;
  final Future<void> Function() onCall911;
  final Future<void> Function(String phone) onCallPas;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 32),
      children: [
        _Hero(state: state),
        const SizedBox(height: 8),
        _Call911Row(onTap: onCall911),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 0),
          child: HairlineHeader(label: 'Paso a paso', count: steps.length),
        ),
        for (final s in steps) _StepRow(n: s.n, text: s.text),
        const SizedBox(height: 16),
        ..._actionsFor(c, state, onSubmit: onSubmit, onCallPas: onCallPas),
      ],
    );
  }

  /// Construye la zona de acción inferior según el estado (slider en A,
  /// CTA al PAS en B, copy sin PAS en el fallback). Devuelve una lista para
  /// poderla spread-ear en `children` del ListView.
  List<Widget> _actionsFor(
    dynamic c,
    ClaimState s, {
    required VoidCallback onSubmit,
    required Future<void> Function(String phone) onCallPas,
  }) {
    if (s is ClaimInitial) {
      return [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConfirmSwipe(
                label: 'Deslizá para avisarle a ${s.pas.name.split(' ').first}',
                onConfirm: onSubmit,
              ),
              const SizedBox(height: 12),
              MangoButton(
                label: 'Llamar a ${s.pas.name.split(' ').first}',
                icon: Icons.call_rounded,
                variant: MangoButtonVariant.outline,
                onTap: () => onCallPas(s.pas.phone),
              ),
            ],
          ),
        ),
      ];
    }
    if (s is ClaimSubmitting) {
      return [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConfirmSwipe(
                label: 'Avisando a ${s.pas.name.split(' ').first}…',
                onConfirm: () {},
                submitting: true,
              ),
              const SizedBox(height: 12),
              MangoButton(
                label: 'Llamar a ${s.pas.name.split(' ').first}',
                icon: Icons.call_rounded,
                variant: MangoButtonVariant.outline,
                onTap: () => onCallPas(s.pas.phone),
              ),
            ],
          ),
        ),
      ];
    }
    if (s is ClaimNotified) {
      return [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
          child: MangoButton(
            label: 'Llamar a ${s.report.pasName.split(' ').first}',
            icon: Icons.call_rounded,
            onTap: () => onCallPas(s.report.pasPhone),
          ),
        ),
      ];
    }
    // ClaimNoPas — fallback sin slider.
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
        child: Text(
          'Todavía no tenés un Productor asignado. Si es urgente y hay heridos, llamá al 911.',
          style: TextStyle(
            fontFamily: MangoFonts.ui,
            fontSize: 13.5,
            color: c.paperDim,
            height: 1.5,
          ),
        ),
      ),
    ];
  }
}

/// Hero — varía según el estado.
class _Hero extends StatelessWidget {
  const _Hero({required this.state});

  final ClaimState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final (String overline, String line1, String line2Italic) = switch (state) {
      ClaimNotified(:final report) => (
          'Ya le avisamos',
          'Tranquilo.',
          '${report.pasName.split(' ').first} ya sabe.',
        ),
      ClaimNoPas() => ('Estamos para ayudarte', 'Respirá.', ''),
      _ => ('¿Qué hago ahora?', 'Respirá.', 'Estamos para ayudarte.'),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Overline(overline, color: c.mango),
          const SizedBox(height: 14),
          Text(
            line1,
            style: TextStyle(
              fontFamily: MangoFonts.display,
              fontSize: 52,
              fontWeight: FontWeight.w400,
              color: c.paper,
              letterSpacing: -1.6,
              height: 0.95,
            ),
          ),
          if (line2Italic.isNotEmpty)
            Text(
              line2Italic,
              style: TextStyle(
                fontFamily: MangoFonts.display,
                fontStyle: FontStyle.italic,
                fontSize: 52,
                fontWeight: FontWeight.w400,
                color: state is ClaimNotified ? c.mango : c.paper,
                letterSpacing: -1.6,
                height: 0.95,
              ),
            ),
        ],
      ),
    );
  }
}

/// Fila prominente para el 911 — siempre visible, copy con sentido de urgencia.
class _Call911Row extends StatelessWidget {
  const _Call911Row({required this.onTap});

  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.hairline)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: c.bad,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: c.bad.withValues(alpha: 0.32),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.sos_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¿Hay alguien herido?',
                      style: TextStyle(
                        fontFamily: MangoFonts.display,
                        fontSize: 22,
                        color: c.paper,
                        letterSpacing: -0.4,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Llamá al 911 ahora',
                      style: TextStyle(
                        fontFamily: MangoFonts.ui,
                        fontSize: 12.5,
                        color: c.paperDim,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: c.bad),
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Text(
                  '911',
                  style: TextStyle(
                    fontFamily: MangoFonts.ui,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: c.bad,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fila de la lista editorial — número mono + título display.
class _StepRow extends StatelessWidget {
  const _StepRow({required this.n, required this.text});

  final String n;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              n,
              style: TextStyle(
                fontFamily: MangoFonts.mono,
                fontSize: 13,
                color: c.paperDim,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: MangoFonts.display,
                fontSize: 22,
                fontWeight: FontWeight.w400,
                color: c.paper,
                letterSpacing: -0.4,
                height: 1.15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Overline('Algo se cortó'),
          const SizedBox(height: 8),
          Text(
            'No pudimos preparar la pantalla.',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Probá de nuevo en un momento.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: c.paperDim),
          ),
        ],
      ),
    );
  }
}
