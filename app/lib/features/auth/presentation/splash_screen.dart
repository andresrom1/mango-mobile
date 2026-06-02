import 'package:flutter/material.dart';

import '../../../core/theme/mango_colors.dart';
import '../../../shared/widgets/mango_logo.dart';
import '../../../shared/widgets/mango_scaffold.dart';

/// Splash mientras el [AuthController] resuelve la sesión (lectura de token +
/// posible refresh contra el backend). El router redirige según el estado.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MangoScaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Logo a todo el ancho menos 20px de cada lado.
            MangoLogo(width: MediaQuery.sizeOf(context).width - 40),
            const SizedBox(height: 40),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2, color: c.paperDim),
            ),
          ],
        ),
      ),
    );
  }
}
