import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../core/theme/mango_tokens.dart';
import '../../../shared/widgets/mango_button.dart';
import '../../../shared/widgets/mango_logo.dart';
import '../../../shared/widgets/mango_scaffold.dart';
import '../application/auth_controller.dart';
import '../domain/auth_exception.dart';

/// Pantalla de login NOIR con Google y Apple (Apple solo en iOS/macOS).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _busy = false;

  bool get _showApple => !kIsWeb && (Platform.isIOS || Platform.isMacOS);

  Future<void> _withBusy(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on AuthException catch (e) {
      if (e.kind == AuthErrorKind.cancelled) return; // silencioso
      if (mounted) _showError(e.message);
    } catch (e, st) {
      debugPrint('[LoginScreen] login failed: $e');
      debugPrint('$st');
      if (mounted) _showError(const AuthException(AuthErrorKind.unknown).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(String message) {
    final c = context.colors;
    final messenger = ScaffoldMessenger.of(context)..clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: c.ink, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontFamily: MangoFonts.ui,
                  color: c.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: c.bad,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final controller = ref.read(authControllerProvider.notifier);

    return MangoScaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            const MangoLogo(height: 28),
            const SizedBox(height: 56),
            Text(
              'Tu cobertura,\nen un solo lugar.',
              style: TextStyle(
                fontFamily: MangoFonts.display,
                fontSize: 36,
                height: 1.05,
                fontWeight: FontWeight.w500,
                color: c.paper,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ingresá con tu cuenta para ver tus pólizas y mantenerte al día.',
              style: TextStyle(
                fontFamily: MangoFonts.ui,
                fontSize: 14,
                height: 1.45,
                color: c.paperDim,
              ),
            ),
            const Spacer(),
            MangoButton(
              label: 'Continuar con Google',
              icon: Icons.g_mobiledata_rounded,
              onTap: _busy ? null : () => _withBusy(controller.signInWithGoogle),
            ),
            if (_showApple) ...[
              const SizedBox(height: 12),
              MangoButton(
                label: 'Continuar con Apple',
                icon: Icons.apple,
                variant: MangoButtonVariant.outline,
                onTap: _busy ? null : () => _withBusy(controller.signInWithApple),
              ),
            ],
            const SizedBox(height: 24),
            if (_busy)
              Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: c.paperDim),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
