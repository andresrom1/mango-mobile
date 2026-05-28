import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/mango_button.dart';
import '../../../shared/widgets/mango_scaffold.dart';
import '../../../shared/widgets/text_atoms.dart';
import '../application/auth_controller.dart';
import '../domain/auth_exception.dart';

/// Vinculación de identidad: el usuario declara su DNI. El backend matchea
/// email (verificado por OAuth) + DNI contra el tomador (Customer).
class LinkDniScreen extends ConsumerStatefulWidget {
  const LinkDniScreen({super.key});

  @override
  ConsumerState<LinkDniScreen> createState() => _LinkDniScreenState();
}

class _LinkDniScreenState extends ConsumerState<LinkDniScreen> {
  final _controller = TextEditingController();
  bool _busy = false;
  String? _errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final dni = _controller.text.trim();
    if (dni.isEmpty || _busy) return;

    setState(() {
      _busy = true;
      _errorMessage = null;
    });

    try {
      await ref.read(authControllerProvider.notifier).submitDni(dni);
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = const AuthException(AuthErrorKind.unknown).message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logout() async {
    await ref.read(authControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return MangoScaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _logout,
                child: Overline('Salir', color: c.paperDim),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Decinos tu DNI',
              style: TextStyle(
                fontFamily: MangoFonts.display,
                fontSize: 32,
                height: 1.05,
                fontWeight: FontWeight.w500,
                color: c.paper,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Lo usamos para vincular tu cuenta con tus pólizas. '
              'Sin DNI no podemos identificarte como tomador.',
              style: TextStyle(
                fontFamily: MangoFonts.ui,
                fontSize: 14,
                height: 1.45,
                color: c.paperDim,
              ),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              style: TextStyle(
                fontFamily: MangoFonts.mono,
                fontSize: 20,
                color: c.paper,
                letterSpacing: 2,
              ),
              cursorColor: c.mango,
              decoration: InputDecoration(
                hintText: '00.000.000',
                hintStyle: TextStyle(color: c.paperFaint, fontFamily: MangoFonts.mono),
                filled: true,
                fillColor: c.inkSoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: c.hairline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: c.hairline),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: c.mango),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              ),
              onSubmitted: (_) => _submit(),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: TextStyle(color: c.bad, fontSize: 13, fontFamily: MangoFonts.ui),
              ),
            ],
            const Spacer(),
            MangoButton(
              label: _busy ? 'Verificando…' : 'Vincular cuenta',
              onTap: _busy ? null : _submit,
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                '¿Problemas? Contactá a tu productor.',
                style: TextStyle(color: c.paperDim, fontSize: 12, fontFamily: MangoFonts.ui),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
