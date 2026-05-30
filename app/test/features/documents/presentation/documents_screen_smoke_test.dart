import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/core/theme/mango_theme.dart';
import 'package:mango_mobile/features/documents/application/documents_controller.dart';
import 'package:mango_mobile/features/documents/domain/document_kind.dart';
import 'package:mango_mobile/features/documents/domain/documents_view.dart';
import 'package:mango_mobile/features/documents/presentation/documents_screen.dart';
import 'package:mango_mobile/features/home/data/home_cache.dart';

/// Smoke test: la pantalla Documentación renderiza la sección Personal + un
/// bloque de vehículo (un slot cargado, el resto vacío) sin crashear. Mockea
/// [documentsControllerProvider] para no tocar drift ni el filesystem.
void main() {
  testWidgets('DocumentsScreen renderiza secciones y slots', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          documentsControllerProvider.overrideWith(_FixtureController.new),
        ],
        child: MaterialApp(
          theme: mangoTheme(),
          home: Scaffold(body: SafeArea(child: const DocumentsScreen())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Sección personal (HairlineHeader pone el label en mayúsculas).
    expect(find.text('PERSONAL', skipOffstage: false), findsOneWidget);
    expect(find.text('Licencia de conducir', skipOffstage: false), findsOneWidget);

    // Bloque del vehículo (alias como título de la card, patente real debajo).
    expect(find.text('El Corolla', skipOffstage: false), findsOneWidget);
    expect(find.text('AE428LM', skipOffstage: false), findsOneWidget);
    expect(find.text('Tarjeta de circulación', skipOffstage: false), findsOneWidget);

    // Estados: al menos un "FALTA CARGAR" en los slots vacíos.
    expect(find.text('FALTA CARGAR', skipOffstage: false), findsWidgets);

    // El CTA y el bloque informativo viven al fondo del ListView (lazy):
    // scrolleamos hasta hacerlos visibles.
    final info = find.text('¿Qué tenés que llevar para circular?');
    await tester.scrollUntilVisible(info, 300, scrollable: find.byType(Scrollable).first);
    expect(info, findsOneWidget);
    expect(find.text('Agregar vehículo'), findsOneWidget);
  });
}

class _FixtureController extends DocumentsController {
  @override
  Future<DocumentsView> build() async => _view();

  DocumentsView _view() {
    final now = DateTime(2026, 5, 30);
    return DocumentsView(
      hasSession: true,
      personal: const [
        DocSlotView(kind: DocKind.licencia, slotId: 'p::licencia'),
      ],
      vehicles: [
        VehicleSection(
          vehicle: DocumentVehicleRow(
            id: 'v1',
            email: 'a@b.com',
            patente: 'AE428LM',
            alias: 'El Corolla',
            createdAt: now,
          ),
          slots: [
            DocSlotView(
              kind: DocKind.tarjetaVerde,
              slotId: 'v1::tarjetaVerde',
              vehicleId: 'v1',
              row: DocumentSlotRow(
                slotId: 'v1::tarjetaVerde',
                email: 'a@b.com',
                vehicleId: 'v1',
                kind: 'tarjetaVerde',
                filename: 'v1_tarjetaVerde.jpg',
                mimeType: 'image/jpeg',
                capturedAt: now,
              ),
              filePath: '/tmp/v1_tarjetaVerde.jpg',
              sizeBytes: 1234,
            ),
            const DocSlotView(
              kind: DocKind.tarjetaCirculacion,
              slotId: 'v1::tarjetaCirculacion',
              vehicleId: 'v1',
            ),
            const DocSlotView(
              kind: DocKind.poliza,
              slotId: 'v1::poliza',
              vehicleId: 'v1',
            ),
            const DocSlotView(
              kind: DocKind.vtv,
              slotId: 'v1::vtv',
              vehicleId: 'v1',
            ),
          ],
        ),
      ],
    );
  }
}
