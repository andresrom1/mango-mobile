import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/hairline_header.dart';
import '../../../shared/widgets/text_atoms.dart';
import '../application/documents_controller.dart';
import '../domain/document_kind.dart';
import '../domain/documents_view.dart';
import 'document_source_sheet.dart';
import 'document_viewer_screen.dart';

/// Pantalla Documentación Digital (Fase 5, spec v2 §4.1). Storage 100% local:
/// una sección Personal (licencia) + un bloque por cada vehículo que el cliente
/// agregue. El cliente es el único responsable de mantener sus papeles al día.
class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final async = ref.watch(documentsControllerProvider);

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No pudimos abrir tus documentos.',
            style: TextStyle(fontFamily: MangoFonts.ui, color: c.bad),
          ),
        ),
      ),
      data: (view) => _Body(view: view),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.view});

  final DocumentsView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;

    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        // ── Hero ──────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Overline('Disponible sin conexión'),
              const SizedBox(height: 12),
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontFamily: MangoFonts.display,
                    fontSize: 48,
                    height: 0.95,
                    letterSpacing: -1.6,
                    color: c.paper,
                  ),
                  children: [
                    const TextSpan(text: 'Tus papeles.\n'),
                    TextSpan(
                      text: 'Siempre con vos.',
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: c.paperDim,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Personal ──────────────────────────────────────────────
        _GroupLabel(
          'Personal',
          countLabel: '${view.personalFilled}/${view.personal.length}',
        ),
        const SizedBox(height: 12),
        _Card(child: _SlotList(slots: view.personal)),

        // ── Vehículos ─────────────────────────────────────────────
        const SizedBox(height: 32),
        _GroupLabel('Vehículos', countLabel: '${view.vehicles.length}'),
        const SizedBox(height: 12),
        if (view.vehicles.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Text(
              'Todavía no agregaste ningún vehículo.',
              style: TextStyle(
                fontFamily: MangoFonts.ui,
                fontSize: 13,
                color: c.paperDim,
              ),
            ),
          ),
        for (final section in view.vehicles) ...[
          _VehicleCard(section: section),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OutlinedButton.icon(
            onPressed: () => _showAddVehicle(context, ref),
            icon: Icon(Icons.add, size: 18, color: c.mango),
            label: Text(
              'Agregar vehículo',
              style: TextStyle(
                fontFamily: MangoFonts.ui,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
                color: c.paper,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: c.hairlineStrong),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: const StadiumBorder(),
            ),
          ),
        ),

        // ── Bloque informativo ────────────────────────────────────
        const SizedBox(height: 40),
        const _CircularInfo(),
      ],
    );
  }
}

/// Etiqueta de grupo (Personal / Vehículos): hairline + label + contador.
class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label, {this.countLabel});

  final String label;
  final String? countLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: HairlineHeader(label: label, countLabel: countLabel),
    );
  }
}

/// Contenedor card NOIR de un bloque (superficie elevada + borde hairline).
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: c.inkSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// Lista de slots dentro de una card, con divisores hairline entre filas.
class _SlotList extends StatelessWidget {
  const _SlotList({required this.slots});

  final List<DocSlotView> slots;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rows = <Widget>[];
    for (var i = 0; i < slots.length; i++) {
      if (i > 0) rows.add(Divider(height: 1, thickness: 1, color: c.hairline));
      rows.add(_SlotRow(slot: slots[i]));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}

/// Card de un vehículo: header con patente/alias + contador + menú, divisor, y
/// sus 4 slots.
class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.section});

  final VehicleSection section;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final v = section.vehicle;
    final hasAlias = v.alias != null && v.alias!.isNotEmpty;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
            child: Row(
              children: [
                Icon(Icons.directions_car_outlined, size: 18, color: c.paperDim),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section.displayName,
                        style: TextStyle(
                          fontFamily: MangoFonts.display,
                          fontSize: 20,
                          letterSpacing: -0.4,
                          color: c.paper,
                        ),
                      ),
                      if (hasAlias)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: MonoLine(v.patente, size: 11, dim: true),
                        ),
                    ],
                  ),
                ),
                Text(
                  '${section.filledCount}/${section.slots.length}',
                  style: TextStyle(
                    fontFamily: MangoFonts.mono,
                    fontSize: 11,
                    color: c.paperDim,
                    letterSpacing: 1,
                  ),
                ),
                _VehicleMenu(section: section),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: c.hairline),
          _SlotList(slots: section.slots),
        ],
      ),
    );
  }
}

/// Fila editorial de un slot. Tap: abre el visor si está cargado, o el selector
/// de origen si está vacío.
class _SlotRow extends ConsumerWidget {
  const _SlotRow({required this.slot});

  final DocSlotView slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final filled = slot.isFilled;

    return InkWell(
      onTap: () => _onTap(context, ref),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          slot.kind.title,
                          style: TextStyle(
                            fontFamily: MangoFonts.display,
                            fontSize: 19,
                            letterSpacing: -0.3,
                            height: 1.1,
                            color: c.paper,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _StatusTag(status: slot.kind.status),
                    ],
                  ),
                  const SizedBox(height: 5),
                  MonoLine(slot.kind.subtitle, size: 11, dim: true),
                  const SizedBox(height: 10),
                  _StateLine(slot: slot),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: filled
                  ? Icon(Icons.chevron_right, size: 18, color: c.paperDim)
                  : Icon(Icons.add, size: 20, color: c.mango),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onTap(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(documentsControllerProvider.notifier);
    if (slot.isFilled) {
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => DocumentViewerScreen(
            slot: slot,
            onReplace: () => _replace(context, ref),
            onDelete: () async {
              await notifier.deleteDocument(slot.slotId);
              return true;
            },
          ),
        ),
      );
    } else {
      final path = await pickDocumentSource(context);
      if (path != null) {
        await notifier.saveDocument(
          kind: slot.kind,
          vehicleId: slot.vehicleId,
          sourcePath: path,
        );
      }
    }
  }

  Future<bool> _replace(BuildContext context, WidgetRef ref) async {
    final path = await pickDocumentSource(context);
    if (path == null) return false;
    await ref.read(documentsControllerProvider.notifier).saveDocument(
          kind: slot.kind,
          vehicleId: slot.vehicleId,
          sourcePath: path,
        );
    return true;
  }
}

/// Línea de estado: punto verde + fecha · tamaño si está cargado, o punto
/// mango + "FALTA CARGAR" si está vacío.
class _StateLine extends StatelessWidget {
  const _StateLine({required this.slot});

  final DocSlotView slot;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (slot.isFilled) {
      return Row(
        children: [
          _Dot(color: c.ok),
          const SizedBox(width: 8),
          MonoLine(_meta(), size: 10.5, dim: true),
        ],
      );
    }
    return Row(
      children: [
        _Dot(color: c.mango),
        const SizedBox(width: 8),
        Text(
          'FALTA CARGAR',
          style: TextStyle(
            fontFamily: MangoFonts.ui,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.6,
            color: c.mango,
          ),
        ),
      ],
    );
  }

  String _meta() {
    final d = slot.capturedAt;
    final fecha = d == null ? '' : _fmtDate(d);
    final size = slot.sizeBytes == null ? '' : _fmtSize(slot.sizeBytes!);
    return [fecha, size].where((s) => s.isNotEmpty).join(' · ');
  }
}

class _StatusTag extends StatelessWidget {
  const _StatusTag({required this.status});

  final DocStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Obligatoria pesa más visualmente; recomendada va atenuada.
    final color = status == DocStatus.obligatoria ? c.paperDim : c.paperFaint;
    return Text(
      status.label.toUpperCase(),
      style: TextStyle(
        fontFamily: MangoFonts.mono,
        fontSize: 9,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.2,
        color: color,
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _VehicleMenu extends ConsumerWidget {
  const _VehicleMenu({required this.section});

  final VehicleSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_horiz, size: 20, color: c.paperDim),
      color: c.inkSoft,
      onSelected: (_) => _confirmRemove(context, ref),
      itemBuilder: (_) => [
        PopupMenuItem<String>(
          value: 'remove',
          child: Text(
            'Quitar vehículo',
            style: TextStyle(fontFamily: MangoFonts.ui, color: c.bad),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    final c = context.colors;
    final filled = section.filledCount;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.inkSoft,
        title: Text(
          'Quitar vehículo',
          style: TextStyle(fontFamily: MangoFonts.ui, color: c.paper),
        ),
        content: Text(
          filled == 0
              ? 'Se va a quitar ${section.vehicle.patente} de tus documentos.'
              : 'Se van a borrar de este dispositivo los $filled documento(s) '
                  'de ${section.vehicle.patente}. No se pueden recuperar.',
          style: TextStyle(fontFamily: MangoFonts.ui, fontSize: 13, color: c.paperDim),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancelar', style: TextStyle(color: c.paperDim)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Quitar', style: TextStyle(color: c.bad)),
          ),
        ],
      ),
    );
    if (ok ?? false) {
      await ref
          .read(documentsControllerProvider.notifier)
          .removeVehicle(section.vehicle.id);
    }
  }
}

/// Bloque informativo: qué documentación hay que llevar para circular.
class _CircularInfo extends StatefulWidget {
  const _CircularInfo();

  @override
  State<_CircularInfo> createState() => _CircularInfoState();
}

class _CircularInfoState extends State<_CircularInfo> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: HairlineHeader(
            label: 'Para circular',
            action: IconButton(
              onPressed: () => setState(() => _open = !_open),
              icon: Icon(
                _open ? Icons.expand_less : Icons.expand_more,
                color: c.paperDim,
                size: 20,
              ),
            ),
          ),
        ),
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
            child: Text(
              '¿Qué tenés que llevar para circular?',
              style: TextStyle(
                fontFamily: MangoFonts.display,
                fontStyle: FontStyle.italic,
                fontSize: 18,
                letterSpacing: -0.3,
                height: 1.4,
                color: c.paperDim,
              ),
            ),
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoPara(
                  'Por ley alcanza con la tarjeta de circulación: su sola '
                  'posesión prueba que el seguro obligatorio está vigente '
                  '(Art. 68, Ley 24.449). La licencia también es obligatoria.',
                ),
                _InfoPara(
                  'La póliza no estás obligado a mostrarla, pero la tenemos a '
                  'mano: en la práctica muchos controles la piden y es más '
                  'rápido mostrarla que discutir.',
                ),
                _InfoPara(
                  'Cuando manejás un auto que no está a tu nombre, necesitás la '
                  'tarjeta verde vigente o una autorización del titular.',
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Text(
            'Los documentos se almacenan en este dispositivo y están '
            'disponibles sin conexión. No los guardamos en ningún servidor.',
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 12,
              height: 1.5,
              color: c.paperDim,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoPara extends StatelessWidget {
  const _InfoPara(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: MangoFonts.ui,
          fontSize: 13,
          height: 1.5,
          color: c.paperDim,
        ),
      ),
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────────

Future<void> _showAddVehicle(BuildContext context, WidgetRef ref) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colors.inkSoft,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _AddVehicleSheet(),
  );
}

String _fmtDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)}.${d.year}';
}

String _fmtSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Sheet para agregar un vehículo: chips de atajo (autos asegurados) + carga
/// manual de patente con alias opcional.
class _AddVehicleSheet extends ConsumerStatefulWidget {
  const _AddVehicleSheet();

  @override
  ConsumerState<_AddVehicleSheet> createState() => _AddVehicleSheetState();
}

class _AddVehicleSheetState extends ConsumerState<_AddVehicleSheet> {
  final _patente = TextEditingController();
  final _alias = TextEditingController();

  @override
  void dispose() {
    _patente.dispose();
    _alias.dispose();
    super.dispose();
  }

  Future<void> _add(String patente, {String? alias}) async {
    if (patente.trim().isEmpty) return;
    await ref
        .read(documentsControllerProvider.notifier)
        .addVehicle(patente: patente, alias: alias);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final suggestions = ref.watch(vehicleSuggestionsProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: 22,
        right: 22,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: c.hairlineStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Agregar vehículo',
            style: TextStyle(
              fontFamily: MangoFonts.display,
              fontSize: 24,
              color: c.paper,
              letterSpacing: -0.4,
            ),
          ),
          if (suggestions.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Overline('Tus autos asegurados'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in suggestions)
                  ActionChip(
                    backgroundColor: c.inkSofter,
                    side: BorderSide(color: c.hairlineStrong),
                    label: Text(
                      s.patente,
                      style: TextStyle(
                        fontFamily: MangoFonts.mono,
                        fontSize: 12,
                        color: c.paper,
                      ),
                    ),
                    onPressed: () => _add(s.patente, alias: s.label),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 22),
          const Overline('O cargá la patente'),
          const SizedBox(height: 10),
          TextField(
            controller: _patente,
            textCapitalization: TextCapitalization.characters,
            style: TextStyle(fontFamily: MangoFonts.mono, color: c.paper),
            decoration: _dec(c, 'Patente'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _alias,
            style: TextStyle(fontFamily: MangoFonts.ui, color: c.paper),
            decoration: _dec(c, 'Nombre (opcional, p. ej. "El de mamá")'),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => _add(_patente.text, alias: _alias.text),
            style: FilledButton.styleFrom(
              backgroundColor: c.mango,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: const StadiumBorder(),
            ),
            child: Text(
              'AGREGAR',
              style: TextStyle(
                fontFamily: MangoFonts.ui,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.8,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _dec(MangoColors c, String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: c.paperFaint, fontFamily: MangoFonts.ui),
        filled: true,
        fillColor: c.inkSofter,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.mango),
        ),
      );
}
