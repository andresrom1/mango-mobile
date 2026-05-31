import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/core/theme/mango_theme.dart';
import 'package:mango_mobile/features/shared_risk/application/conductors_controller.dart';
import 'package:mango_mobile/features/shared_risk/domain/conductor.dart';
import 'package:mango_mobile/features/shared_risk/presentation/manage_conductors_screen.dart';

/// Smoke test: la pantalla de "Personas con acceso" renderiza la lista de
/// conductores y el CTA de compartir, mockeando el controller (sin red).
void main() {
  const polizaId = 42;

  testWidgets('renderiza conductores + copy honesto + CTA', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conductorsControllerProvider(polizaId)
              .overrideWith(_FakeConductorsController.new),
        ],
        child: MaterialApp(
          theme: mangoTheme(),
          home: const ManageConductorsScreen(
            polizaId: polizaId,
            vehicleLabel: 'Toyota Corolla 2021',
            patente: 'AE428LM',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Toyota Corolla 2021'), findsOneWidget);
    expect(find.text('Sofía'), findsOneWidget);
    expect(find.textContaining('No reciben los documentos'), findsOneWidget);
    // MangoButton renderiza el label en mayúsculas.
    expect(find.text('COMPARTIR VEHÍCULO', skipOffstage: false), findsOneWidget);
  });

  testWidgets('al llegar al máximo oculta el CTA y avisa', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conductorsControllerProvider(polizaId)
              .overrideWith(_FullConductorsController.new),
        ],
        child: MaterialApp(
          theme: mangoTheme(),
          home: const ManageConductorsScreen(
            polizaId: polizaId,
            vehicleLabel: 'Toyota Corolla 2021',
            patente: 'AE428LM',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('COMPARTIR VEHÍCULO', skipOffstage: false), findsNothing);
    expect(find.textContaining('máximo de 2', skipOffstage: false),
        findsOneWidget);
  });
}

class _FakeConductorsController extends ConductorsController {
  @override
  Future<List<Conductor>> build(int polizaId) async => const [
        Conductor(
          id: 1,
          email: 'sofia@example.com',
          name: 'Sofía',
          status: 'pendiente',
        ),
      ];
}

class _FullConductorsController extends ConductorsController {
  @override
  Future<List<Conductor>> build(int polizaId) async => const [
        Conductor(id: 1, email: 'a@example.com', name: 'A', status: 'pendiente'),
        Conductor(id: 2, email: 'b@example.com', name: 'B', status: 'pendiente'),
      ];
}
