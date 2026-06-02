import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/core/theme/mango_theme.dart';
import 'package:mango_mobile/features/home/application/home_controller.dart';
import 'package:mango_mobile/features/home/domain/home_bundle.dart';
import 'package:mango_mobile/features/home/presentation/home_screen.dart';

/// Smoke test: la Home renderiza el JSON real del seed sin crashear.
///
/// Mockea [homeControllerProvider] con la fixture en lugar de tocar red /
/// drift. Las cards de abajo del fold se buscan con `skipOffstage: false`
/// porque el ListView las lazy-rinde fuera de la ventana visible.
void main() {
  testWidgets('HomeScreen renderiza el fixture del seed', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeControllerProvider.overrideWith(_FixtureHomeController.new),
        ],
        child: MaterialApp(
          theme: mangoTheme(),
          home: Scaffold(body: SafeArea(child: const HomeScreen())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Toyota Corolla 2021', skipOffstage: false), findsOneWidget);
    expect(find.text('Andy', skipOffstage: false), findsOneWidget);
    expect(find.text('Honda Civic 2022', skipOffstage: false), findsOneWidget);
    expect(find.textContaining('Tomás Iglesias', skipOffstage: false),
        findsOneWidget);

    // Las cards arrancan colapsadas: la suma asegurada vive en el body, así que
    // se ve recién al expandir. Tocamos la primera card para abrirla.
    await tester.tap(find.text('Toyota Corolla 2021'));
    await tester.pumpAndSettle();
    expect(find.textContaining('14.200.000', skipOffstage: false), findsOneWidget);

    // "Compartir MANGO" cierra el feed (spec v3.0 §4.7). Es el último ítem del
    // ListView lazy, así que hay que scrollear hasta él para materializarlo.
    final shareCard = find.text('Pasá el dato');
    await tester.scrollUntilVisible(
      shareCard,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(shareCard, findsOneWidget);
  });
}

class _FixtureHomeController extends HomeController {
  @override
  Future<HomeBundle> build() async {
    final raw = jsonDecode(
      File('test/fixtures/polizas_response.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    return HomeBundle.fromJson(raw);
  }

  @override
  Future<void> refresh() async {}
}
