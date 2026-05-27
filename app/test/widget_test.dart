import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/app.dart';

void main() {
  testWidgets('la app arranca en el Home', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MangoApp()));
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Tuve un siniestro'.toUpperCase()), findsOneWidget);
  });
}
