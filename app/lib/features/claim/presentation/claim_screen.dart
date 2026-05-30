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
    final swipe = _swipeFor(state, onSubmit);
    final callButton = _callButtonFor(state, onCallPas);

    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 32),
      children: [
        _Hero(state: state),
        const SizedBox(height: 8),
        _Call911Row(onTap: onCall911),
        // Acción principal: el swipe es la decisión clave del flujo y va
        // ARRIBA, antes de los pasos, separado del CTA de llamada para que
        // no compitan visualmente. En Estado B (ya avisamos) y sin PAS no
        // aplica el swipe.
        if (swipe != null) ...[
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: swipe,
          ),
        ],
        // Fallback "sin PAS": explicamos por qué no hay swipe.
        if (state is ClaimNoPas) ...[
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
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
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 32, 22, 0),
          child: HairlineHeader(label: 'Paso a paso', count: steps.length),
        ),
        for (final s in steps) _StepRow(n: s.n, text: s.text),
        // CTA de llamada al final — "escape hatch" si querés hablarle en vivo.
        if (callButton != null) ...[
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: callButton,
          ),
        ],
      ],
    );
  }

  /// Devuelve el [ConfirmSwipe] del estado, o null si no aplica (Estado B / sin PAS).
  Widget? _swipeFor(ClaimState s, VoidCallback onSubmit) {
    if (s is ClaimInitial) {
      return ConfirmSwipe(
        label: 'Deslizá para avisarle a ${s.pas.name.split(' ').first}',
        onConfirm: onSubmit,
      );
    }
    if (s is ClaimSubmitting) {
      return ConfirmSwipe(
        label: 'Avisando a ${s.pas.name.split(' ').first}…',
        onConfirm: () {},
        submitting: true,
      );
    }
    return null;
  }

  /// Devuelve el CTA de llamada al PAS según el estado, o null si no hay PAS
  /// (no podemos llamar a un teléfono inexistente).
  ///
  /// En Estado A/Submitting el botón es **outline** (acción secundaria — el
  /// swipe es la principal). En Estado B es **filled** (es la única acción
  /// disponible, así que toma protagonismo).
  Widget? _callButtonFor(
    ClaimState s,
    Future<void> Function(String phone) onCallPas,
  ) {
    final ({String name, String phone})? pas = switch (s) {
      ClaimInitial(:final pas) => (name: pas.name, phone: pas.phone),
      ClaimSubmitting(:final pas) => (name: pas.name, phone: pas.phone),
      ClaimNotified(:final report) => (
          name: report.pasName,
          phone: report.pasPhone,
        ),
      ClaimNoPas() => null,
    };
    if (pas == null) return null;
    return MangoButton(
      label: 'Llamar a ${pas.name.split(' ').first}',
      icon: Icons.call_rounded,
      variant: s is ClaimNotified
          ? MangoButtonVariant.filled
          : MangoButtonVariant.outline,
      onTap: () => onCallPas(pas.phone),
    );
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
/// Banda urgente para llamar al 911.
///
/// Fondo rojo emergencia sólido, texto blanco display grande, ícono SOS con
/// pulse, pill "911 →" en blanco. La idea es que se lea como "alarma" y no
/// como "una fila más del listado". Stateful porque necesita el
/// `AnimationController` del pulse.
///
/// Usa un rojo dedicado y NO el token `bad` (salmón) — `bad` está pensado
/// para errores soft (snackbars de validación) y no comunica suficiente
/// urgencia para una emergencia real.
class _Call911Row extends StatefulWidget {
  const _Call911Row({required this.onTap});

  /// Rojo de emergencia — más saturado y oscuro que `bad`.
  static const Color emergencyRed = Color(0xFFD92020);

  final Future<void> Function() onTap;

  @override
  State<_Call911Row> createState() => _Call911RowState();
}

class _Call911RowState extends State<_Call911Row>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Material(
        color: _Call911Row.emergencyRed,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Row(
              children: [
                // Ícono SOS con pulse: anillo blanco que se expande y se desvanece.
                SizedBox(
                  width: 52,
                  height: 52,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _pulse,
                        builder: (_, _) {
                          final t = _pulse.value;
                          return Container(
                            width: 36 + 18 * t,
                            height: 36 + 18 * t,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5 - 0.5 * t),
                                width: 2,
                              ),
                            ),
                          );
                        },
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.sos_rounded,
                          color: _Call911Row.emergencyRed,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '¿Hay alguien herido?',
                        style: TextStyle(
                          fontFamily: MangoFonts.display,
                          fontSize: 26,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.6,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Llamá al 911 ahora',
                        style: TextStyle(
                          fontFamily: MangoFonts.ui,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.92),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
                // Pill "911 →" en blanco sobre el fondo rojo.
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '911',
                        style: TextStyle(
                          fontFamily: MangoFonts.ui,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: _Call911Row.emergencyRed,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: _Call911Row.emergencyRed,
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
