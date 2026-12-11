import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/location_disclosure.dart';
import '../../../shared/widgets/widgets.dart';
import '../application/emergency_controller.dart';
import '../application/emergency_state.dart';
import '../domain/emergency_contact.dart';
import '../domain/emergency_tracking.dart';

/// "Necesito Ayuda" — spec v3 §4.3.
///
/// Feature de emergencia **personal** (no patrimonial; los choques van a
/// Siniestro). Rediseño: en vez de un menú de severidades que obliga a
/// auto-clasificarse —algo que la persona en pánico hace peor— el screen lidera
/// con UNA acción primaria ("Necesito ayuda" → tracking en vivo) más el 911
/// siempre accesible. Los contactos de confianza son el ancla superior: sin
/// ellos el aviso no le llega a nadie.
///
///  - **911** → `tel:911` + (por defecto) aviso a contactos. Siempre visible.
///  - **Necesito ayuda** → tracking en tiempo real + WhatsApp a contactos.
///  - **Dejar de compartir** → revoca el tracking (solo con tracking activo).
class EmergencyScreen extends ConsumerStatefulWidget {
  const EmergencyScreen({super.key});

  @override
  ConsumerState<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends ConsumerState<EmergencyScreen>
    with WidgetsBindingObserver {
  bool _busy = false;
  String? _busyLabel;

  bool _readyForTracking = false;
  bool _readyForContactNotice = false;
  bool _configuringPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    // Al volver del background: el tracking pudo expirar (4hs) y el usuario pudo
    // haber tocado el permiso en Ajustes.
    if (lifecycle == AppLifecycleState.resumed) {
      ref.read(emergencyControllerProvider.notifier).refresh();
      _checkPermission();
    }
  }

  Future<void> _checkPermission() async {
    final controller = ref.read(emergencyControllerProvider.notifier);
    final noticeReady = await controller.canUseLocation();
    final trackingReady =
        noticeReady && await controller.canUseLocation(tracking: true);
    if (!mounted) return;
    setState(() {
      _readyForContactNotice = noticeReady;
      _readyForTracking = trackingReady;
    });
  }

  // Preparar permisos y compartir ubicación son acciones separadas.
  Future<void> _activatePermissions() async {
    if (_configuringPermission) return;
    _configuringPermission = true;
    try {
      final controller = ref.read(emergencyControllerProvider.notifier);
      final hasConsent = await controller.hasLocationConsent();
      if (!mounted) return;
      if (!hasConsent) {
        final accepted = await showLocationDisclosure(
          context,
          icon: Icons.sos_outlined,
          title: 'Activar ubicación para emergencias',
          description: 'Cuando elegís «Estoy bien», MANGO envía tu ubicación '
              'de ese momento a nuestros servidores para avisarles a tus '
              'contactos de confianza dónde estás.\n\n'
              'Cuando iniciás un SOS con seguimiento, MANGO envía tu ubicación '
              'precisa mientras el seguimiento está activo, incluso con la '
              'aplicación cerrada o sin uso, con la pantalla bloqueada o '
              'mientras usás otra app.',
          detailTitle: 'Vos tenés el control',
          detail: 'Cualquier persona que tenga el enlace de seguimiento puede '
              'consultarlo hasta que se revoque o se cumplan cuatro horas '
              'desde el inicio.\n\n'
              'Para las alertas del SMN, MANGO usa la ubicación en segundo '
              'plano para comparar tu posición con la zona del aviso en tu '
              'teléfono. Las alertas se habilitan por separado.',
          note: 'Activar el permiso solo prepara esta función. Vos elegís '
              'cuándo enviar un aviso o iniciar un seguimiento.',
          acceptLabel: 'Activar',
        );
        if (!accepted || !mounted || !await controller.acceptLocation()) return;
      }
      await controller.requestLocation();
      if (mounted) await _checkPermission();
    } finally {
      _configuringPermission = false;
    }
  }

  Future<void> _startSharing() async {
    if (_busy) return;
    final controller = ref.read(emergencyControllerProvider.notifier);
    final ready = await controller.canUseLocation(tracking: true);
    if (!mounted) return;
    if (!ready) {
      await _activatePermissions();
      return;
    }
    await _run(controller.startSharing, busyLabel: 'Avisando a tus contactos…');
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Corre una acción asíncrona del controller mostrando overlay de progreso.
  Future<void> _run(Future<String?> Function() action, {String? busyLabel}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _busyLabel = busyLabel;
    });
    final error = await action();
    if (mounted) {
      setState(() {
        _busy = false;
        _busyLabel = null;
      });
    }
    if (error != null) _snack(error);
  }

  Future<void> _on911() async {
    final notifyContacts = await _confirm911();
    if (notifyContacts == null) return; // canceló

    // La llamada es prioridad: abrimos el discador primero.
    await launchUrl(Uri(scheme: 'tel', path: '911'));

    // Por defecto (checkbox destildado) también avisamos a los contactos
    // con ubicación estática, sin frenar la llamada.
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
      builder: (_) => _Call911Sheet(canNotify: _readyForContactNotice),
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
          'El teléfono dejará de enviar tu ubicación. Con conexión, MANGO revocará el enlace.',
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
      await _run(
        () => ref.read(emergencyControllerProvider.notifier).stopSharing(),
        busyLabel: 'Cortando el envío…',
      );
    }
  }

  Emergency911Band _band() => Emergency911Band(onTap: _on911);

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
              ...async.when(
                loading: () => [
                  _band(),
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Center(
                      child: CircularProgressIndicator(
                          color: c.mango, strokeWidth: 2),
                    ),
                  ),
                ],
                error: (_, _) => [
                  _band(),
                  const SizedBox(height: 24),
                  _ContactsLoadError(
                    onRetry: () =>
                        ref.read(emergencyControllerProvider.notifier).refresh(),
                  ),
                ],
                data: (data) {
                  if (data.isSharing) {
                    return [
                      _band(),
                      const SizedBox(height: 28),
                      _SharingPanel(
                        tracking: data.activeTracking!,
                        onShare: () => _share(data.activeTracking!.trackingUrl),
                        onStop: _confirmStop,
                      ),
                    ];
                  }
                  return _coldChildren(data);
                },
              ),
            ],
          ),
          if (_busy)
            ColoredBox(
              color: Colors.black.withValues(alpha: 0.4),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: c.mango, strokeWidth: 2),
                    if (_busyLabel != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _busyLabel!,
                        style: TextStyle(
                          fontFamily: MangoFonts.ui,
                          fontSize: 14,
                          color: c.paper,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Estado en frío (sin tracking): ancla de contactos → readiness → 911 →
  /// acción primaria.
  List<Widget> _coldChildren(EmergencyData data) {
    return [
      if (data.hasContacts)
        _ContactsAnchor(
          contacts: data.contacts,
          onTap: () => context.push('/ayuda/contactos'),
        )
      else
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 0),
          child: _NoContactsWarning(
            onConfig: () => context.push('/ayuda/contactos'),
          ),
        ),
      if (!_readyForTracking)
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
          child: _PermissionWarning(onActivate: _activatePermissions),
        ),
      const SizedBox(height: 20),
      _band(),
      if (data.hasContacts) ...[
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: _NeedHelpButton(
            onTap: _startSharing,
          ),
        ),
      ],
    ];
  }
}

/// Ancla superior: los contactos de confianza, con nombres reales. Es a la vez
/// información (a quién le llega el aviso) y acceso al CRUD existente. El CRUD no
/// se modifica desde acá: esta fila solo lee y navega.
class _ContactsAnchor extends StatelessWidget {
  const _ContactsAnchor({required this.contacts, required this.onTap});

  final List<EmergencyContact> contacts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final names = contacts.map((e) => e.name).join(' · ');
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: c.hairline),
            bottom: BorderSide(color: c.hairline),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Overline('Contactos de confianza'),
                  const SizedBox(height: 6),
                  Text(
                    names,
                    style: TextStyle(
                      fontFamily: MangoFonts.ui,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: c.paper,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Icon(Icons.edit_outlined, size: 20, color: c.paperDim),
          ],
        ),
      ),
    );
  }
}

/// Acción primaria del screen: arranca el tracking en vivo. Tarjeta mango sólida
/// (no una fila plana) para que se lea como "el botón", con copy que dice quién
/// recibe el aviso y cómo.
class _NeedHelpButton extends StatelessWidget {
  const _NeedHelpButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: c.mango.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: c.mango,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Necesito ayuda',
                        style: TextStyle(
                          fontFamily: MangoFonts.display,
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          letterSpacing: -0.6,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tus contactos reciben un WhatsApp de MANGO y siguen '
                        'tu ubicación en vivo.',
                        style: TextStyle(
                          fontFamily: MangoFonts.ui,
                          fontSize: 13.5,
                          color: Colors.white.withValues(alpha: 0.92),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                const Icon(Icons.my_location_rounded, color: Colors.white, size: 26),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Aviso de readiness: falta el permiso de ubicación background. Se resuelve
/// acá, en frío — nunca con un diálogo del sistema en medio de la emergencia.
class _PermissionWarning extends StatelessWidget {
  const _PermissionWarning({required this.onActivate});

  final VoidCallback onActivate;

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
              Icon(Icons.warning_amber_rounded, size: 18, color: c.warn),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Falta un permiso para que funcione en una emergencia',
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
            Platform.isAndroid
                ? 'Habilitá la ubicación precisa mientras usás Mango para '
                    'poder iniciar un seguimiento cuando lo necesites.'
                : 'Habilitá la ubicación precisa todo el tiempo para compartir '
                    'tu posición mientras dure el seguimiento.',
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 13,
              color: c.paperDim,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          MangoButton(
            label: 'Activar',
            icon: Icons.lock_open_rounded,
            height: 44,
            onTap: onActivate,
          ),
        ],
      ),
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

  Future<void> _copyLink(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: tracking.trackingUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('Enlace copiado')));
  }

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
            'Tus contactos pueden ver dónde estás en tiempo real.',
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Overline('Enlace de seguimiento'),
                      const SizedBox(height: 6),
                      MonoLine(tracking.trackingUrl, size: 12),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => _copyLink(context),
                  icon: Icon(Icons.copy_rounded, size: 20, color: c.paperDim),
                  tooltip: 'Copiar enlace',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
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

/// Aviso cuando no hay contactos: sin ellos, "Necesito ayuda" no llega a nadie.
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
            'Agregá contactos de confianza para que podamos avisarles en caso de emergencia.',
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
  const _Call911Sheet({required this.canNotify});

  final bool canNotify;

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
            if (widget.canNotify) InkWell(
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
              onTap: () => Navigator.of(context).pop(widget.canNotify && !_dontNotify),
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
