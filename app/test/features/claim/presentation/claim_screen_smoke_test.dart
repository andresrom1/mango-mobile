import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/core/theme/mango_theme.dart';
import 'package:mango_mobile/features/claim/application/claim_controller.dart';
import 'package:mango_mobile/features/claim/application/claim_state.dart';
import 'package:mango_mobile/features/claim/domain/claim_report.dart';
import 'package:mango_mobile/features/claim/presentation/claim_screen.dart';
import 'package:mango_mobile/features/claim/presentation/widgets/confirm_swipe.dart';
import 'package:mango_mobile/features/home/domain/pas.dart';

/// Smoke test: la pantalla renderiza cada estado del flujo sin crashear y
/// muestra los textos clave del spec v2 §4.2.
void main() {
  const pas = Pas(
    id: 1,
    name: 'Andrés Romero',
    matricula: '88.241',
    phone: '+5491100000000',
  );

  Future<void> pumpWith(WidgetTester tester, ClaimState state) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          claimControllerProvider.overrideWith(() => _FakeController(state)),
        ],
        child: MaterialApp(
          theme: mangoTheme(),
          home: const Scaffold(body: SafeArea(child: ClaimScreen())),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Estado A: hero, 911, 5 pasos, swipe y CTA al PAS', (tester) async {
    await pumpWith(tester, const ClaimInitial(pas: pas));

    expect(find.text('Respirá.', skipOffstage: false), findsOneWidget);
    expect(find.text('¿Hay alguien herido?', skipOffstage: false), findsOneWidget);
    expect(find.text('911', skipOffstage: false), findsOneWidget);
    expect(find.text('01', skipOffstage: false), findsOneWidget);
    expect(find.text('05', skipOffstage: false), findsOneWidget);
    // El ConfirmSwipe vive al final del ListView (acciones); scrolleamos.
    final swipe = find.byType(ConfirmSwipe);
    await tester.scrollUntilVisible(
      swipe,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(swipe, findsOneWidget);
    // MangoButton uppercasea el label.
    expect(find.textContaining('LLAMAR A ANDRÉS'), findsOneWidget);
  });

  testWidgets('Estado B: header post-aviso y sin swipe', (tester) async {
    final report = ClaimReport(
      pasName: 'Andrés Romero',
      pasPhone: '+5491100000000',
      notifiedAt: DateTime.parse('2026-05-30T18:00:00-03:00'),
    );
    await pumpWith(tester, ClaimNotified(report: report));

    expect(find.text('Tranquilo.', skipOffstage: false), findsOneWidget);
    expect(find.text('Andrés ya sabe.', skipOffstage: false), findsOneWidget);
    expect(find.text('911', skipOffstage: false), findsOneWidget);
    final callBtn = find.textContaining('LLAMAR A ANDRÉS');
    await tester.scrollUntilVisible(
      callBtn,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(callBtn, findsOneWidget);
    expect(find.byType(ConfirmSwipe, skipOffstage: false), findsNothing);
  });

  testWidgets('Estado sin PAS: copy de marca, sin swipe', (tester) async {
    await pumpWith(tester, const ClaimNoPas());

    final copy = find.textContaining('Todavía no tenés un Productor');
    await tester.scrollUntilVisible(
      copy,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(copy, findsOneWidget);
    expect(find.byType(ConfirmSwipe, skipOffstage: false), findsNothing);
  });
}

class _FakeController extends ClaimController {
  _FakeController(this._state);
  final ClaimState _state;

  @override
  Future<ClaimState> build() async => _state;
}
