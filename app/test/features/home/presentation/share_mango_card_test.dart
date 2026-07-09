import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/core/config/env_config.dart';
import 'package:mango_mobile/core/theme/mango_theme.dart';
import 'package:mango_mobile/features/home/presentation/share_mango_card.dart';

/// Tests de "Compartir MANGO" (spec v3.0 §4.7): copy canónico de la card +
/// que el mensaje compartido lleva el link con UTM genérico de canal.
void main() {
  testWidgets('ShareMangoCard muestra el copy canónico y el CTA', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: mangoTheme(),
        home: const Scaffold(body: ShareMangoCard()),
      ),
    );

    expect(find.text('Pasá el dato'), findsOneWidget);
    expect(
      find.textContaining('crece de boca en boca'),
      findsOneWidget,
    );
    // El label del botón se renderiza uppercase (MangoButton).
    expect(find.text('COMPARTIR'), findsOneWidget);
  });

  test('el mensaje compartido lleva el link con UTM genérico, en primera persona',
      () {
    final msg = ShareMangoCard.shareMessage;

    // Primera persona, apoyado en los tres features de tranquilidad diaria.
    expect(msg, contains('Tengo mi auto asegurado en MANGO'));
    expect(msg, contains('productor de verdad'));
    expect(msg, contains('tormenta'));
    expect(msg, contains('papeles del auto'));

    // Link público con UTM de canal (medición agregada, no por usuario).
    expect(msg, contains(EnvConfig.appShareUrl));
    expect(msg, contains('utm_source=app_share'));
  });
}
