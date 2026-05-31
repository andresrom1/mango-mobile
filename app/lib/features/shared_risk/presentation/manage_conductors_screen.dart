import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../core/utils/mango_date.dart';
import '../../../shared/widgets/widgets.dart';
import '../application/conductors_controller.dart';
import '../domain/conductor.dart';

/// "Personas con acceso" a un vehículo propio (lado titular, spec v2 §4.6).
///
/// Llega desde la fila "Compartir vehículo" de la card de póliza en la Home.
/// Recibe `polizaId` por ruta y `label`/`patente` por `extra` para el header.
class ManageConductorsScreen extends ConsumerWidget {
  const ManageConductorsScreen({
    super.key,
    required this.polizaId,
    required this.vehicleLabel,
    required this.patente,
  });

  final int polizaId;
  final String vehicleLabel;
  final String patente;

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _share(String email) async {
    await SharePlus.instance.share(
      ShareParams(
        text: 'Te di acceso a mi $vehicleLabel en MANGO. Bajá la app y entrá '
            'con tu mail ($email) para verlo.',
      ),
    );
  }

  Future<void> _openInviteForm(BuildContext context, WidgetRef ref) async {
    final result = await showModalBottomSheet<({String name, String email})>(
      context: context,
      backgroundColor: context.colors.inkSoft,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _InviteForm(vehicleLabel: vehicleLabel),
    );
    if (result == null) return;

    final error = await ref
        .read(conductorsControllerProvider(polizaId).notifier)
        .invitar(name: result.name, email: result.email);
    if (!context.mounted) return;
    if (error != null) {
      _snack(context, error);
    } else {
      // Modelo sin aceptación: ya tiene acceso. Ofrecemos avisarle.
      await _share(result.email);
    }
  }

  Future<void> _confirmRevoke(
    BuildContext context,
    WidgetRef ref,
    Conductor conductor,
  ) async {
    final c = context.colors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: c.inkSoft,
        title: Text(
          '¿Quitar el acceso de ${conductor.displayName}?',
          style: TextStyle(
              color: c.paper, fontFamily: MangoFonts.ui, fontSize: 18),
        ),
        content: Text(
          'Va a dejar de ver este vehículo en su MANGO.',
          style: TextStyle(color: c.paperDim, fontFamily: MangoFonts.ui),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancelar', style: TextStyle(color: c.paperDim)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Quitar acceso',
                style: TextStyle(color: Emergency911Band.emergencyRed)),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final error = await ref
        .read(conductorsControllerProvider(polizaId).notifier)
        .revocar(conductor.id);
    if (context.mounted && error != null) _snack(context, error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final async = ref.watch(conductorsControllerProvider(polizaId));
    final conductores = async.valueOrNull ?? const <Conductor>[];
    final canInvite =
        conductores.length < ConductorsController.maxConductores;

    return MangoScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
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
          const Overline('Vehículo compartido'),
          const SizedBox(height: 8),
          Text(vehicleLabel, style: Theme.of(context).textTheme.headlineMedium),
          if (patente.isNotEmpty) ...[
            const SizedBox(height: 6),
            MonoLine(spacedPatente(patente), dim: true, size: 12),
          ],
          const SizedBox(height: 16),
          Text(
            'Las personas con acceso pueden ver la cobertura de este vehículo y '
            'contactar a tu PAS. No reciben los documentos que cargaste en tu '
            'teléfono.',
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 13.5,
              color: c.paperDim,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          HairlineHeader(
            label: 'Personas con acceso',
            count: conductores.length,
          ),
          const SizedBox(height: 4),
          if (async.isLoading && async.valueOrNull == null)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Center(
                child: CircularProgressIndicator(color: c.mango, strokeWidth: 2),
              ),
            )
          else if (async.hasError && async.valueOrNull == null)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Text(
                'No pudimos cargar las personas con acceso. Probá de nuevo.',
                style: TextStyle(
                    fontFamily: MangoFonts.ui, fontSize: 13, color: c.paperDim),
              ),
            )
          else ...[
            if (conductores.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Text(
                  'Todavía no compartiste este vehículo con nadie.',
                  style: TextStyle(
                      fontFamily: MangoFonts.ui,
                      fontSize: 14,
                      color: c.paperDim),
                ),
              ),
            for (final conductor in conductores)
              _ConductorRow(
                conductor: conductor,
                onShare: () => _share(conductor.email),
                onRevoke: () => _confirmRevoke(context, ref, conductor),
              ),
            const SizedBox(height: 20),
            if (canInvite)
              MangoButton(
                label: 'Compartir vehículo',
                icon: Icons.person_add_alt_1_rounded,
                variant: MangoButtonVariant.outline,
                onTap: () => _openInviteForm(context, ref),
              )
            else
              Text(
                'Llegaste al máximo de ${ConductorsController.maxConductores} '
                'personas para este vehículo.',
                style: TextStyle(
                    fontFamily: MangoFonts.ui, fontSize: 13, color: c.paperDim),
              ),
          ],
        ],
      ),
    );
  }
}

class _ConductorRow extends StatelessWidget {
  const _ConductorRow({
    required this.conductor,
    required this.onShare,
    required this.onRevoke,
  });

  final Conductor conductor;
  final VoidCallback onShare;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasName = conductor.name != null && conductor.name!.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  conductor.displayName,
                  style: TextStyle(
                    fontFamily: MangoFonts.ui,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: c.paper,
                  ),
                ),
                if (hasName) ...[
                  const SizedBox(height: 4),
                  Text(
                    conductor.email,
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
          IconButton(
            onPressed: onShare,
            icon: Icon(Icons.ios_share_rounded, size: 20, color: c.paperDim),
            tooltip: 'Compartir invitación',
          ),
          IconButton(
            onPressed: onRevoke,
            icon: Icon(Icons.do_not_disturb_on_outlined,
                size: 20, color: Emergency911Band.emergencyRed),
            tooltip: 'Quitar acceso',
          ),
        ],
      ),
    );
  }
}

/// Formulario de invitación. Devuelve `(name, email)` o null. Incluye la
/// aclaración honesta sobre documentos justo en el momento de cargar los datos.
class _InviteForm extends StatefulWidget {
  const _InviteForm({required this.vehicleLabel});

  final String vehicleLabel;

  @override
  State<_InviteForm> createState() => _InviteFormState();
}

class _InviteFormState extends State<_InviteForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    final email = _email.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Completá el nombre.');
      return;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'Revisá el email, no parece válido.');
      return;
    }
    Navigator.of(context).pop((name: name, email: email));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          20,
          22,
          20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Compartir vehículo',
              style: TextStyle(
                fontFamily: MangoFonts.display,
                fontSize: 26,
                color: c.paper,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'La persona con la que compartís el vehículo no recibe la '
              'documentación que tenés en tu dispositivo.',
              style: TextStyle(
                fontFamily: MangoFonts.ui,
                fontSize: 13,
                color: c.paperDim,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _name,
              style: TextStyle(color: c.paper, fontFamily: MangoFonts.ui),
              textCapitalization: TextCapitalization.words,
              decoration: _decoration(c, 'Nombre'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _email,
              style: TextStyle(color: c.paper, fontFamily: MangoFonts.ui),
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'\s')),
              ],
              decoration: _decoration(c, 'Email', error: _error),
            ),
            const SizedBox(height: 24),
            MangoButton(label: 'Compartir', onTap: _submit),
          ],
        ),
      ),
    );
  }

  InputDecoration _decoration(MangoColors c, String label, {String? error}) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: c.paperDim, fontFamily: MangoFonts.ui),
      errorText: error,
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: c.hairlineStrong),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: c.mango),
      ),
    );
  }
}
