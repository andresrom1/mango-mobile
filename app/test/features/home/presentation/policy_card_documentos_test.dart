import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/core/theme/mango_theme.dart';
import 'package:mango_mobile/features/home/domain/poliza.dart';
import 'package:mango_mobile/features/home/domain/vehicle_metadata.dart';
import 'package:mango_mobile/features/home/presentation/policy_card.dart';

/// La acción "Descargar documentación" aparece SOLO si `tiene_documentos`
/// (doc v3 §1.2) — y no se confunde con "Compartir vehículo".
void main() {
  Poliza poliza({required bool tieneDocumentos}) => Poliza(
        id: 7,
        riskId: 3,
        label: 'Volkswagen Amarok',
        patente: 'AG217OC',
        numero: '1822203',
        company: 'Triunfo',
        coverage: 'C – Robo e Incendio',
        coverageDetail: 'detalle',
        sumAsegurada: 35000000,
        cuota: 61849,
        estado: PolizaEstado.vigente,
        metadata: const VehicleMetadata(patente: 'AG217OC'),
        tieneDocumentos: tieneDocumentos,
      );

  Widget host(Poliza p) => MaterialApp(
        theme: mangoTheme(),
        home: Scaffold(
          body: PolicyCard(
            poliza: p,
            expanded: true,
            onToggle: () {},
            onShareVehicle: () {},
            onDownloadDocs: () {},
          ),
        ),
      );

  testWidgets('muestra la acción cuando tiene_documentos == true',
      (tester) async {
    await tester.pumpWidget(host(poliza(tieneDocumentos: true)));
    await tester.pumpAndSettle();

    expect(find.text('Descargar documentación'), findsOneWidget);
    expect(find.text('Compartir vehículo'), findsOneWidget);
  });

  testWidgets('oculta la acción cuando tiene_documentos == false',
      (tester) async {
    await tester.pumpWidget(host(poliza(tieneDocumentos: false)));
    await tester.pumpAndSettle();

    expect(find.text('Descargar documentación'), findsNothing);
    // La otra acción del pie sigue intacta.
    expect(find.text('Compartir vehículo'), findsOneWidget);
  });

  testWidgets('toca "Descargar documentación" y dispara el callback',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: mangoTheme(),
        home: Scaffold(
          body: PolicyCard(
            poliza: poliza(tieneDocumentos: true),
            expanded: true,
            onToggle: () {},
            onDownloadDocs: () => tapped = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Descargar documentación'));
    expect(tapped, isTrue);
  });
}
