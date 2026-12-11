import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/core/theme/mango_theme.dart';
import 'package:mango_mobile/features/weather/presentation/alertas_config_screen.dart';
import 'package:mango_mobile/features/weather/data/weather_prefs_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Smoke test: la pantalla de Configuración de Alertas renderiza las 4
/// severidades, la atribución CC BY 4.0 y aplica los defaults (Severa + Extrema
/// prendidas; Moderada y Menor apagadas).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'rechazar o cerrar el aviso deja las alertas sin consentimiento',
    (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: mangoTheme(),
            home: const AlertasConfigScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Activar alertas'));
      await tester.pumpAndSettle();
      expect(find.text('Activar alertas meteorológicas'), findsOneWidget);
      await tester.tap(find.text('Ahora no'));
      await tester.pumpAndSettle();
      expect((await WeatherPrefsStore.open()).hasLocationConsent, isFalse);

      await tester.tap(find.text('Activar alertas'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Activar alertas meteorológicas'), findsNothing);
      expect((await WeatherPrefsStore.open()).hasLocationConsent, isFalse);
    },
  );

  testWidgets('AlertasConfigScreen renderiza severidades y atribución', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: mangoTheme(),
          home: const Scaffold(body: SafeArea(child: AlertasConfigScreen())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Extrema'), findsOneWidget);
    expect(find.text('Severa'), findsOneWidget);
    expect(find.text('Moderada'), findsOneWidget);
    expect(find.text('Menor'), findsOneWidget);

    expect(
      find.textContaining('CC BY 4.0', skipOffstage: false),
      findsOneWidget,
    );

    // Defaults: Extrema y Severa prendidas; Moderada y Menor apagadas.
    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switches, hasLength(4));
    expect(switches[0].value, isTrue); // Extrema
    expect(switches[1].value, isTrue); // Severa
    expect(switches[2].value, isFalse); // Moderada
    expect(switches[3].value, isFalse); // Menor
  });
}
