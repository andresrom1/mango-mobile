import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/widgets.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/auth_state.dart';
import '../../shared_risk/data/shared_risks_api.dart';
import '../application/home_controller.dart';
import '../application/policy_document_messaging.dart';
import '../domain/home_bundle.dart';
import '../domain/poliza.dart';
import '../domain/shared_risk.dart';
import 'pas_block.dart';
import 'policy_card.dart';
import 'policy_documents_sheet.dart';
import 'share_mango_card.dart';
import 'shared_risk_card.dart';

/// Pantalla principal — stack de pólizas + bloque PAS + cuenta compartida.
///
/// Refresh strategy (spec v2 §"Refresco de datos"): pull-to-refresh + pull
/// al volver al foreground. Sin polling.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Push "documento nuevo" en foreground → refrescamos para reflejar
    // `tiene_documentos` al instante (doc v3 §3).
    policyDocReceivedTick.addListener(_onPolicyDocReceived);
  }

  @override
  void dispose() {
    policyDocReceivedTick.removeListener(_onPolicyDocReceived);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onPolicyDocReceived() {
    ref.read(homeControllerProvider.notifier).refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(homeControllerProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final async = ref.watch(homeControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const MangoLogo(height: 48.4),
              Row(
                children: [
                  CircleIcon(
                    icon: Icons.notifications_none_rounded,
                    badge: true,
                    onTap: () {},
                  ),
                  const SizedBox(width: 12),
                  const _ProfileAvatar(),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: async.when(
            loading: () => const _LoadingState(),
            error: (e, _) => _ErrorState(
              onRetry: () =>
                  ref.read(homeControllerProvider.notifier).refresh(),
            ),
            data: (bundle) => RefreshIndicator(
              backgroundColor: c.inkSoft,
              color: c.mango,
              onRefresh: () =>
                  ref.read(homeControllerProvider.notifier).refresh(),
              child: bundle.isEmpty
                  ? const _EmptyState()
                  : _HomeContent(bundle: bundle),
            ),
          ),
        ),
      ],
    );
  }
}

/// Avatar de Firebase en el header de Inicio. Es el único punto de entrada a
/// Perfil (que salió del bottom nav). Tap → push a la pantalla full de Perfil.
class _ProfileAvatar extends ConsumerWidget {
  const _ProfileAvatar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final auth = ref.watch(authControllerProvider);
    final avatarUrl = auth is AuthAuthenticated ? auth.user.avatarUrl : null;

    return GestureDetector(
      onTap: () => context.push('/perfil'),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: c.inkSoft,
          shape: BoxShape.circle,
          border: Border.all(color: c.hairline),
          image: avatarUrl != null
              ? DecorationImage(image: NetworkImage(avatarUrl), fit: BoxFit.cover)
              : null,
        ),
        child: avatarUrl == null
            ? Icon(Icons.person_outline_rounded, size: 20, color: c.paperDim)
            : null,
      ),
    );
  }
}

class _HomeContent extends ConsumerStatefulWidget {
  const _HomeContent({required this.bundle});

  final HomeBundle bundle;

  @override
  ConsumerState<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends ConsumerState<_HomeContent> {
  /// Tracking de expansión por id de póliza / risk_id en compartidos.
  late final Set<String> _expanded;

  @override
  void initState() {
    super.initState();
    // Todas las cards arrancan colapsadas; se expanden al tocarlas.
    _expanded = {};
  }

  void _toggle(String key) {
    setState(() {
      if (!_expanded.add(key)) _expanded.remove(key);
    });
  }

  void _openSharing(Poliza poliza) {
    context.push(
      '/vehiculo-compartido/${poliza.id}',
      extra: (label: poliza.label, patente: poliza.patente ?? ''),
    );
  }

  void _openDocuments(Poliza poliza) {
    showPolicyDocumentsSheet(
      context,
      polizaId: poliza.id,
      label: poliza.label,
    );
  }

  Future<void> _confirmRemove(SharedRisk risk) async {
    final c = context.colors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: c.inkSoft,
        title: Text(
          '¿Quitar ${risk.label}?',
          style: TextStyle(
              color: c.paper, fontFamily: MangoFonts.ui, fontSize: 18),
        ),
        content: Text(
          'Se va a dejar de mostrar en tu inicio. El titular puede volver a '
          'compartirlo más adelante.',
          style: TextStyle(color: c.paperDim, fontFamily: MangoFonts.ui),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancelar', style: TextStyle(color: c.paperDim)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Quitar', style: TextStyle(color: c.mango)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    try {
      await ref.read(sharedRisksApiProvider).quitarVehiculo(risk.riskId);
      await ref.read(homeControllerProvider.notifier).refresh();
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text('No pudimos quitar el vehículo. Probá de nuevo.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bundle = widget.bundle;
    final pas = bundle.pas;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        if (pas != null) ...[
          PasBlock(pas: pas),
          const SizedBox(height: 22),
        ],
        if (bundle.polizasPropias.isNotEmpty) ...[
          _SectionLabel(label: 'Tus pólizas', count: bundle.polizasPropias.length),
          const SizedBox(height: 10),
          for (var i = 0; i < bundle.polizasPropias.length; i++) ...[
            PolicyCard(
              poliza: bundle.polizasPropias[i],
              expanded: _expanded.contains('p:${bundle.polizasPropias[i].id}'),
              onToggle: () => _toggle('p:${bundle.polizasPropias[i].id}'),
              onShareVehicle: () => _openSharing(bundle.polizasPropias[i]),
              onDownloadDocs: () => _openDocuments(bundle.polizasPropias[i]),
              highlight: i == 0,
            ),
            if (i < bundle.polizasPropias.length - 1)
              const SizedBox(height: 12),
          ],
        ],
        if (bundle.riesgosCompartidos.isNotEmpty) ...[
          const SizedBox(height: 28),
          _SectionLabel(
            label: 'Compartidos conmigo',
            count: bundle.riesgosCompartidos.length,
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < bundle.riesgosCompartidos.length; i++) ...[
            SharedRiskCard(
              risk: bundle.riesgosCompartidos[i],
              expanded:
                  _expanded.contains('s:${bundle.riesgosCompartidos[i].riskId}'),
              onToggle: () =>
                  _toggle('s:${bundle.riesgosCompartidos[i].riskId}'),
              onRemove: () => _confirmRemove(bundle.riesgosCompartidos[i]),
            ),
            if (i < bundle.riesgosCompartidos.length - 1)
              const SizedBox(height: 12),
          ],
        ],
        // Último ítem del feed: "Compartir MANGO" (spec v3.0 §4.7). Se llega
        // scrolleando, no interrumpe. Arrancar abajo a propósito.
        const SizedBox(height: 28),
        const ShareMangoCard(fullWidth: false),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
      child: Row(
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: c.paper,
              letterSpacing: 2.2,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '· ${count.toString().padLeft(2, '0')}',
            style: TextStyle(
              fontFamily: MangoFonts.mono,
              fontSize: 10,
              color: c.paperDim,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        color: context.colors.mango,
        strokeWidth: 2,
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Overline('No pudimos cargar'),
          const SizedBox(height: 8),
          Text(
            'Algo se cortó entre vos y el servidor.',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Probá de nuevo en un momento.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: c.paperDim),
          ),
          const SizedBox(height: 24),
          OutlinePill(
            label: 'Reintentar',
            size: PillSize.lg,
            onTap: onRetry,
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
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 60),
        const Overline('Sin pólizas'),
        const SizedBox(height: 8),
        Text(
          'Todavía no tenés ninguna póliza activa.',
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Cuando tengas una, aparece acá.',
          style:
              Theme.of(context).textTheme.bodyLarge?.copyWith(color: c.paperDim),
        ),
      ],
    );
  }
}
