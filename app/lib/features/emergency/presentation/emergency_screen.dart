import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/widgets.dart';
import '../application/emergency_controller.dart';
import '../application/emergency_state.dart';
import '../domain/emergency_tracking.dart';

/// "Necesito Ayuda" — spec v2 §4.3.
///
/// Pantalla full pusheada (fuera del bottom nav) con los 4 estados:
///  1. Estoy bien → ubicación estática a contactos.
///  2. Necesito que vengan → tracking en tiempo real + Share del link.
///  3. 911 → `tel:911` + (por defecto) aviso a contactos.
///  4. Dejar de compartir → revoca el tracking.
///
/// El 911 está siempre visible y accesible aunque falle la carga de contactos.
class EmergencyScreen extends ConsumerStatefulWidget {
  const EmergencyScreen({super.key});

  @override
  ConsumerState<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends ConsumerState<EmergencyScreen>
    with WidgetsBindingObserver {
  bool _busy = false;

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
    // El tracking pudo expirar (4hs) mientras la app estaba en background.
    if (lifecycle == AppLifecycleState.resumed) {
      ref.read(emergencyControllerProvider.notifier).refresh();
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Corre una acción asíncrona del controller mostrando overlay de progreso.
  Future<void> _run(Future<String?> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    final error = await action();
    if (mounted) setState(() => _busy = false);
    if (error != null) _snack(error);
  }

  Future<void> _on911() async {
    final notifyContacts = await _confirm911();
    if (notifyContacts == null) return; // canceló

    // La llamada es prioridad: abrimos el discador primero.
    await launchUrl(Uri(scheme: 'tel', path: '911'));

    // Por defecto (checkbox destildado) también avisamos a los contactos
    // con ubicación estática (Estado 1), sin frenar la llamada.
    if (notifyContacts) {
      final error =
          await ref.read(emergencyControllerProvider.notifier).sendImBien();
      if (error != null) _snack(error);
    }
  }

  /// Bottom sheet del 911. Devuelve true (avisar contactos), false (no avisar)
  /// o null si canceló. El checkbox "No avisar" arranca DESTILDADO: por defecto
  /// sí avisamos a los contactos (coherente con el spec §4.3 Estado 3).
  Future<bool?> _confirm911() {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: context.colors.inkSoft,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _Call911Sheet(),
    );
  }

  Future<void> _share(String url) async {
    await SharePlus.instance.share(
      ShareParams(
        text: 'Estoy compartiendo mi ubicación en tiempo real. Seguime acá: $url',
      ),
    );
  }

  Future<void> _confirmStop() async {
    final c = context.colors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: c.inkSoft,
        title: Text('¿Dejar de compartir tu ubicación?',
            style: TextStyle(color: c.paper, fontFamily: MangoFonts.ui, fontSize: 18)),
        content: Text(
          'Tus contactos van a dejar de ver dónde estás. El enlace queda inválido.',
          style: TextStyle(color: c.paperDim, fontFamily: MangoFonts.ui, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancelar', style: TextStyle(color: c.paperDim)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Dejar de compartir',
                style: TextStyle(color: Emergency911Band.emergencyRed)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _run(() =>
          ref.read(emergencyControllerProvider.notifier).stopSharing());
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final async = ref.watch(emergencyControllerProvider);

    return MangoScaffold(
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 32),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => context.pop(),
                    icon: Icon(Icons.arrow_back, color: c.paper),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: HairlineHeader(overline: 'SOS', label: 'Necesito ayuda'),
              ),
              const SizedBox(height: 20),
              // El 911 siempre visible, aunque falle la carga de contactos.
              Emergency911Band(onTap: _on911),
              const SizedBox(height: 28),
              async.when(
                loading: () => Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Center(
                    child: CircularProgressIndicator(
                        color: c.mango, strokeWidth: 2),
                  ),
                ),
                error: (_, _) => _ContactsLoadError(
                  onRetry: () =>
                      ref.read(emergencyControllerProvider.notifier).refresh(),
                ),
                data: (data) => data.isSharing
                    ? _SharingPanel(
                        tracking: data.activeTracking!,
                        onShare: () => _share(data.activeTracking!.trackingUrl),
                        onStop: _confirmStop,
                      )
                    : _ActionsPanel(
                        data: data,
                        onImBien: () => _run(() => ref
                            .read(emergencyControllerProvider.notifier)
                            .sendImBien()),
                        onStartSharing: () => _run(() => ref
                            .read(emergencyControllerProvider.notifier)
                            .startSharing()),
                        onConfigContacts: () => context.push('/ayuda/contactos'),
                      ),
              ),
            ],
          ),
          if (_busy)
            ColoredBox(
              color: Colors.black.withValues(alpha: 0.4),
              child: Center(
                child: CircularProgressIndicator(color: c.mango, strokeWidth: 2),
              ),
            ),
        ],
      ),
    );
  }
}

/// Acciones cuando NO estamos compartiendo: Estado 1 + Estado 2 + contactos.
class _ActionsPanel extends StatelessWidget {
  const _ActionsPanel({
    required this.data,
    required this.onImBien,
    required this.onStartSharing,
    required this.onConfigContacts,
  });

  final EmergencyData data;
  final VoidCallback onImBien;
  final VoidCallback onStartSharing;
  final VoidCallback onConfigContacts;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!data.hasContacts)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
            child: _NoContactsWarning(onConfig: onConfigContacts),
          ),
        _ActionTile(
          icon: Icons.check_circle_outline_rounded,
          accent: c.ok,
          title: 'Estoy bien',
          subtitle: 'Avisamos a tus contactos dónde estás. Sin seguimiento.',
          onTap: data.hasContacts ? onImBien : null,
        ),
        _ActionTile(
          icon: Icons.my_location_rounded,
          accent: c.mango,
          title: 'Necesito que vengan',
          subtitle:
              'Compartís tu ubicación en tiempo real con tus contactos hasta '
              'que la cortes vos (máximo 4 horas).',
          onTap: data.hasContacts ? onStartSharing : null,
        ),
        const SizedBox(height: 12),
        _ContactsRow(count: data.contacts.length, onTap: onConfigContacts),
      ],
    );
  }
}

/// Panel cuando el tracking está activo (Estado 2 en curso).
class _SharingPanel extends StatelessWidget {
  const _SharingPanel({
    required this.tracking,
    required this.onShare,
    required this.onStop,
  });

  final EmergencyTracking tracking;
  final Future<void> Function() onShare;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _LivePulse(color: c.mango),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Estás compartiendo tu ubicación',
                  style: TextStyle(
                    fontFamily: MangoFonts.display,
                    fontSize: 24,
                    color: c.paper,
                    letterSpacing: -0.6,
                    height: 1.05,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Tus contactos pueden seguir dónde estás en tiempo real. Se actualiza '
            'cada 2 minutos y se corta solo a las 4 horas, o cuando lo frenes vos.',
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 13.5,
              color: c.paperDim,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.inkSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.hairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Overline('Enlace de seguimiento'),
                const SizedBox(height: 6),
                MonoLine(tracking.trackingUrl, size: 12),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MangoButton(
            label: 'Compartir enlace',
            icon: Icons.ios_share_rounded,
            onTap: onShare,
          ),
          const SizedBox(height: 10),
          MangoButton(
            label: 'Dejar de compartir',
            icon: Icons.stop_circle_outlined,
            variant: MangoButtonVariant.outline,
            onTap: onStop,
          ),
        ],
      ),
    );
  }
}

/// Tarjeta de acción (Estado 1 / Estado 2). Si [onTap] es null, se ve atenuada.
class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.hairline)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: accent, size: 26),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: MangoFonts.display,
                        fontSize: 24,
                        color: c.paper,
                        letterSpacing: -0.5,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: MangoFonts.ui,
                        fontSize: 13,
                        color: c.paperDim,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fila "Contactos de confianza (X/3)" → abre el CRUD.
class _ContactsRow extends StatelessWidget {
  const _ContactsRow({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.hairline)),
        ),
        child: Row(
          children: [
            Icon(Icons.contacts_outlined, size: 20, color: c.paperDim),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Contactos de confianza',
                    style: TextStyle(
                      fontFamily: MangoFonts.ui,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: c.paper,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count de 3 configurados',
                    style: TextStyle(
                      fontFamily: MangoFonts.ui,
                      fontSize: 12,
                      color: c.paperDim,
                    ),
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

/// Aviso cuando no hay contactos: sin ellos, los Estados 1 y 2 no llegan a nadie.
class _NoContactsWarning extends StatelessWidget {
  const _NoContactsWarning({required this.onConfig});

  final VoidCallback onConfig;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.warn.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.warn.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 18, color: c.warn),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Todavía no tenés contactos de confianza',
                  style: TextStyle(
                    fontFamily: MangoFonts.ui,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: c.paper,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Sin contactos no podemos avisarle a nadie. Agregá hasta 3.',
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 13,
              color: c.paperDim,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          MangoButton(
            label: 'Agregar contactos',
            icon: Icons.person_add_alt_1_rounded,
            height: 44,
            onTap: onConfig,
          ),
        ],
      ),
    );
  }
}

/// Estado de error de la carga de contactos — el 911 sigue accesible arriba.
class _ContactsLoadError extends StatelessWidget {
  const _ContactsLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No pudimos cargar tus contactos.',
            style: TextStyle(
                fontFamily: MangoFonts.ui, fontSize: 15, color: c.paper),
          ),
          const SizedBox(height: 12),
          MangoButton(
            label: 'Reintentar',
            variant: MangoButtonVariant.outline,
            height: 44,
            onTap: onRetry,
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet del 911 con el checkbox de discreción.
class _Call911Sheet extends StatefulWidget {
  const _Call911Sheet();

  @override
  State<_Call911Sheet> createState() => _Call911SheetState();
}

class _Call911SheetState extends State<_Call911Sheet> {
  /// Por defecto SÍ avisamos a los contactos → el checkbox "No avisar" arranca
  /// destildado.
  bool _dontNotify = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Llamar al 911',
              style: TextStyle(
                fontFamily: MangoFonts.display,
                fontSize: 26,
                color: c.paper,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vamos a abrir el teléfono para que llames a emergencias.',
              style: TextStyle(
                fontFamily: MangoFonts.ui,
                fontSize: 13.5,
                color: c.paperDim,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => setState(() => _dontNotify = !_dontNotify),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Checkbox(
                      value: _dontNotify,
                      onChanged: (v) => setState(() => _dontNotify = v ?? false),
                      activeColor: c.mango,
                    ),
                    Expanded(
                      child: Text(
                        'No avisar a mis contactos',
                        style: TextStyle(
                          fontFamily: MangoFonts.ui,
                          fontSize: 14,
                          color: c.paper,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            MangoButton(
              label: 'Llamar al 911',
              icon: Icons.call_rounded,
              // Devuelve true si hay que avisar a los contactos.
              onTap: () => Navigator.of(context).pop(!_dontNotify),
            ),
          ],
        ),
      ),
    );
  }
}

/// Puntito que late, para "en vivo".
class _LivePulse extends StatefulWidget {
  const _LivePulse({required this.color});

  final Color color;

  @override
  State<_LivePulse> createState() => _LivePulseState();
}

class _LivePulseState extends State<_LivePulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.35, end: 1).animate(_ctrl),
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    );
  }
}
