import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/hairline_header.dart';
import '../../../shared/widgets/mango_scaffold.dart';
import '../../claim/presentation/widgets/confirm_swipe.dart';
import '../application/auth_controller.dart';
import '../domain/auth_exception.dart';

/// Baja de la cuenta de MANGO.
///
/// Es una pantalla aparte y no un diálogo a propósito: la acción es
/// irreversible, y el usuario tiene que poder leer sin apuro qué se borra y —
/// sobre todo — qué NO. Borrar la cuenta de la app no da de baja el seguro, y
/// confundir las dos cosas sería caro para el cliente.
///
/// El segundo paso es el mismo swipe que confirma un siniestro: un gesto
/// intencional, no un botón que se toca sin querer.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  bool _submitting = false;

  Future<void> _confirm() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    try {
      await ref.read(authControllerProvider.notifier).deleteAccount();
      // Sin cuenta, el guard del router manda a /login solo. No navegamos
      // desde acá para no pelearle al redirect.
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      final message = e is AuthException
          ? e.message
          : 'No pudimos borrar tu cuenta. Intentá de nuevo en un momento.';
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return MangoScaffold(
      body: SafeArea(
        child: ListView(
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
            const HairlineHeader(overline: '02', label: 'Eliminar cuenta'),
            const SizedBox(height: 28),
            Text(
              'Esto no se puede deshacer.',
              style: TextStyle(
                fontFamily: MangoFonts.display,
                fontSize: 28,
                height: 1.15,
                color: c.paper,
              ),
            ),
            const SizedBox(height: 28),
            _Block(
              title: 'Qué se borra',
              accent: c.bad,
              items: const [
                'Tu cuenta de MANGO y el acceso desde todos tus dispositivos.',
                'Tus contactos de emergencia.',
                'Los vehículos que compartiste y los que te compartieron a vos.',
                'Todo lo que guardaste en este teléfono: los documentos que '
                    'cargaste y el historial de avisos.',
              ],
            ),
            const SizedBox(height: 24),
            _Block(
              title: 'Qué no se borra',
              accent: c.mango,
              items: const [
                'Tu póliza sigue vigente. Borrar la cuenta de la app no da de '
                    'baja el seguro.',
                'Los datos de tu contrato quedan en los registros de tu '
                    'Productor, que está obligado a conservarlos.',
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Si lo que querés es dar de baja la póliza, hablá con tu '
              'Productor: desde acá no se hace.',
              style: TextStyle(
                fontFamily: MangoFonts.ui,
                fontSize: 13,
                height: 1.45,
                color: c.paperDim,
              ),
            ),
            const SizedBox(height: 36),
            ConfirmSwipe(
              label: 'Deslizá para borrar tu cuenta',
              submitting: _submitting,
              onConfirm: _confirm,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Bloque de bullets con una barra de acento a la izquierda.
class _Block extends StatelessWidget {
  const _Block({
    required this.title,
    required this.accent,
    required this.items,
  });

  final String title;
  final Color accent;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: c.inkSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: MangoFonts.ui,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: c.paper,
            ),
          ),
          const SizedBox(height: 10),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 10),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontFamily: MangoFonts.ui,
                        fontSize: 13.5,
                        height: 1.45,
                        color: c.paperDim,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
