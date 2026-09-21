import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/core/theme/mango_theme.dart';
import 'package:mango_mobile/features/auth/application/auth_controller.dart';
import 'package:mango_mobile/features/auth/domain/auth_state.dart';
import 'package:mango_mobile/features/auth/domain/auth_user.dart';
import 'package:mango_mobile/features/auth/presentation/delete_account_screen.dart';
import 'package:mango_mobile/features/claim/presentation/widgets/confirm_swipe.dart';

/// La pantalla de baja tiene una responsabilidad que no es cosmética: dejar
/// claro que borrar la cuenta NO da de baja el seguro. Si esa copy se pierde en
/// un refactor, el cliente puede creer que canceló una póliza que sigue viva.
void main() {
  Future<_FakeAuthController> pump(WidgetTester tester) async {
    final fake = _FakeAuthController();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authControllerProvider.overrideWith(() => fake)],
        child: MaterialApp(
          theme: mangoTheme(),
          home: const DeleteAccountScreen(),
        ),
      ),
    );
    await tester.pump();
    return fake;
  }

  testWidgets('avisa que la póliza sigue vigente', (tester) async {
    await pump(tester);

    expect(find.text('Qué se borra', skipOffstage: false), findsOneWidget);
    expect(find.text('Qué no se borra', skipOffstage: false), findsOneWidget);
    expect(
      find.textContaining('no da de baja el seguro', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.textContaining('hablá con tu Productor', skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('confirma con swipe, no con un botón', (tester) async {
    await pump(tester);

    expect(find.byType(ConfirmSwipe, skipOffstage: false), findsOneWidget);
    // Nada de botones de confirmación sueltos que se toquen sin querer.
    expect(find.widgetWithText(TextButton, 'Borrar'), findsNothing);
    expect(find.widgetWithText(ElevatedButton, 'Borrar'), findsNothing);
  });

  testWidgets('el swipe completo dispara el borrado', (tester) async {
    final fake = await pump(tester);

    await tester.scrollUntilVisible(
      find.byType(ConfirmSwipe),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    final swipe = tester.getRect(find.byType(ConfirmSwipe));
    await tester.timedDragFrom(
      Offset(swipe.left + 32, swipe.center.dy),
      Offset(swipe.width - 64, 0),
      const Duration(milliseconds: 300),
    );
    await tester.pump();

    expect(fake.deleteCalls, 1);
  });
}

class _FakeAuthController extends AuthController {
  int deleteCalls = 0;

  @override
  AuthState build() => const AuthAuthenticated(
    user: AuthUser(id: 1, name: 'Andrés', email: 'a@example.com'),
  );

  @override
  Future<void> deleteAccount() async {
    deleteCalls++;
  }
}
