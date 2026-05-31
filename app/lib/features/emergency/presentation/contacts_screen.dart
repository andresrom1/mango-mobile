import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/widgets.dart';
import '../application/emergency_controller.dart';
import '../domain/emergency_contact.dart';

/// CRUD de contactos de confianza (spec v2 §4.3). Máx 3, validación E.164.
///
/// Al abrir, pide el permiso de ubicación "mientras la app está en uso" (el
/// escalado a "siempre" ocurre recién al activar el Estado 2). Así el feature
/// queda configurado de a poco, sin pedir el permiso fuerte de entrada.
class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  @override
  void initState() {
    super.initState();
    // Permiso foreground al configurar el feature (spec §4.3). No bloqueamos la
    // UI ni insistimos: el escalado a background es al activar el Estado 2.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (await Permission.location.isDenied) {
        await Permission.location.request();
      }
    });
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openForm({EmergencyContact? existing}) async {
    final result = await showModalBottomSheet<({String name, String phone})>(
      context: context,
      backgroundColor: context.colors.inkSoft,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ContactForm(existing: existing),
    );
    if (result == null) return;

    final notifier = ref.read(emergencyControllerProvider.notifier);
    final error = existing == null
        ? await notifier.addContact(result.name, result.phone)
        : await notifier.editContact(existing.id!, result.name, result.phone);
    if (error != null) _snack(error);
  }

  Future<void> _confirmDelete(EmergencyContact contact) async {
    final c = context.colors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: c.inkSoft,
        title: Text('¿Eliminar a ${contact.name}?',
            style: TextStyle(color: c.paper, fontFamily: MangoFonts.ui, fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancelar', style: TextStyle(color: c.paperDim)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Eliminar',
                style: TextStyle(color: Emergency911Band.emergencyRed)),
          ),
        ],
      ),
    );
    if (ok == true && contact.id != null) {
      final error = await ref
          .read(emergencyControllerProvider.notifier)
          .removeContact(contact.id!);
      if (error != null) _snack(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final async = ref.watch(emergencyControllerProvider);
    final contacts = async.valueOrNull?.contacts ?? const <EmergencyContact>[];
    final canAdd = contacts.length < EmergencyContact.maxPerAccount;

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
          HairlineHeader(
            overline: 'SOS',
            label: 'Contactos de confianza',
            count: contacts.length,
          ),
          const SizedBox(height: 16),
          Text(
            'Hasta 3 personas que reciben un WhatsApp con tu ubicación cuando '
            'pedís ayuda. Usá su número de WhatsApp con código de país.',
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 13.5,
              color: c.paperDim,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          if (async.isLoading && async.valueOrNull == null)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Center(
                child: CircularProgressIndicator(color: c.mango, strokeWidth: 2),
              ),
            )
          else ...[
            for (final contact in contacts)
              _ContactRow(
                contact: contact,
                onEdit: () => _openForm(existing: contact),
                onDelete: () => _confirmDelete(contact),
              ),
            const SizedBox(height: 20),
            if (canAdd)
              MangoButton(
                label: 'Agregar contacto',
                icon: Icons.person_add_alt_1_rounded,
                variant: MangoButtonVariant.outline,
                onTap: () => _openForm(),
              )
            else
              Text(
                'Llegaste al máximo de ${EmergencyContact.maxPerAccount} contactos.',
                style: TextStyle(
                    fontFamily: MangoFonts.ui, fontSize: 13, color: c.paperDim),
              ),
          ],
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.contact,
    required this.onEdit,
    required this.onDelete,
  });

  final EmergencyContact contact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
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
                  contact.name,
                  style: TextStyle(
                    fontFamily: MangoFonts.ui,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: c.paper,
                  ),
                ),
                const SizedBox(height: 4),
                MonoLine(contact.phone, dim: true, size: 13),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: Icon(Icons.edit_outlined, size: 20, color: c.paperDim),
          ),
          IconButton(
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline_rounded,
                size: 20, color: Emergency911Band.emergencyRed),
          ),
        ],
      ),
    );
  }
}

/// Formulario de alta/edición de contacto. Devuelve `(name, phone)` o null.
class _ContactForm extends StatefulWidget {
  const _ContactForm({this.existing});

  final EmergencyContact? existing;

  @override
  State<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<_ContactForm> {
  late final TextEditingController _name =
      TextEditingController(text: widget.existing?.name ?? '');
  late final TextEditingController _phone =
      TextEditingController(text: widget.existing?.phone ?? '+54 9 ');
  String? _phoneError;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    // Normalizamos el teléfono a E.164: sacamos espacios y guiones que el
    // usuario suele escribir (+54 9 11 ... → +54911...).
    final phone = _phone.text.replaceAll(RegExp(r'[\s-]'), '');
    if (name.isEmpty) {
      setState(() => _phoneError = 'Completá el nombre.');
      return;
    }
    if (!EmergencyContact.isValidPhone(phone)) {
      setState(() => _phoneError =
          'Número inválido. Usá formato internacional: +549XXXXXXXXXX');
      return;
    }
    Navigator.of(context).pop((name: name, phone: phone));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isEdit = widget.existing != null;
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
              isEdit ? 'Editar contacto' : 'Nuevo contacto',
              style: TextStyle(
                fontFamily: MangoFonts.display,
                fontSize: 26,
                color: c.paper,
                letterSpacing: -0.6,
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
              controller: _phone,
              style: TextStyle(color: c.paper, fontFamily: MangoFonts.mono),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
              ],
              decoration: _decoration(c, 'WhatsApp (+54 9...)', error: _phoneError),
            ),
            const SizedBox(height: 24),
            MangoButton(
              label: isEdit ? 'Guardar' : 'Agregar',
              onTap: _submit,
            ),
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
