import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/app.dart';

void main() {
  testWidgets('arranca y resuelve al login sin sesión', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MangoApp()));

    // Permitimos que el bootstrap async resuelva (secure_storage falla en tests,
    // el AuthController atrapa el error y cae a Unauthenticated).
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    await tester.pump();

    expect(find.text('Continuar con Google'.toUpperCase()), findsOneWidget);
  });
}
