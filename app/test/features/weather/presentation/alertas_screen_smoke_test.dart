import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/core/theme/mango_theme.dart';
import 'package:mango_mobile/features/weather/presentation/alertas_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Smoke test: la pestaña Alertas (ahora historial de avisos) renderiza el
/// estado vacío y la atribución CC BY 4.0 cuando no hay avisos guardados.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AlertasScreen muestra estado vacío y atribución', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: mangoTheme(),
          home: const Scaffold(body: SafeArea(child: AlertasScreen())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Todavía no recibiste avisos en tu zona'), findsOneWidget);
    expect(find.textContaining('CC BY 4.0', skipOffstage: false), findsOneWidget);
  });
}
