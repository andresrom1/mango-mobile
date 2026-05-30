import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/core/theme/mango_theme.dart';
import 'package:mango_mobile/features/claim/presentation/widgets/confirm_swipe.dart';

void main() {
  testWidgets('ConfirmSwipe renderiza el label inicial', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: mangoTheme(),
        home: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: ConfirmSwipe(label: 'Deslizá', onConfirm: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(ConfirmSwipe), findsOneWidget);
    expect(find.text('Deslizá'), findsOneWidget);
  });
}
