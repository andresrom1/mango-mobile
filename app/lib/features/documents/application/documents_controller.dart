import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../home/application/home_controller.dart';
import '../data/documents_repository.dart';
import '../domain/document_kind.dart';
import '../domain/documents_view.dart';

part 'documents_controller.g.dart';

/// Estado de Documentación Digital (Fase 5). Arma las secciones (Personal + un
/// bloque por vehículo) a partir de la metadata local. Sin red.
@Riverpod(keepAlive: true)
class DocumentsController extends _$DocumentsController {
  @override
  Future<DocumentsView> build() async {
    return _load();
  }

  Future<DocumentsView> _load() async {
    final repo = ref.read(documentsRepositoryProvider);
    if (!repo.hasSession) {
      return const DocumentsView(
        hasSession: false,
        personal: [],
        vehicles: [],
      );
    }

    final vehicles = await repo.vehicles();
    final slots = await repo.slots();
    final bySlotId = {for (final s in slots) s.slotId: s};

    Future<DocSlotView> view(DocKind kind, {String? vehicleId}) async {
      final slotId = repo.slotIdFor(kind, vehicleId: vehicleId);
      final row = bySlotId[slotId];
      if (row == null) {
        return DocSlotView(kind: kind, slotId: slotId, vehicleId: vehicleId);
      }
      return DocSlotView(
        kind: kind,
        slotId: slotId,
        vehicleId: vehicleId,
        row: row,
        filePath: await repo.filePathFor(row),
        sizeBytes: await repo.sizeOf(row),
      );
    }

    final personal = [
      for (final kind in DocKind.personalKinds) await view(kind),
    ];

    final sections = <VehicleSection>[];
    for (final v in vehicles) {
      sections.add(
        VehicleSection(
          vehicle: v,
          slots: [
            for (final kind in DocKind.vehicleKinds)
              await view(kind, vehicleId: v.id),
          ],
        ),
      );
    }

    return DocumentsView(
      hasSession: true,
      personal: personal,
      vehicles: sections,
    );
  }

  Future<void> _reload() async {
    state = AsyncData(await _load());
  }

  Future<void> addVehicle({required String patente, String? alias}) async {
    await ref.read(documentsRepositoryProvider).addVehicle(
          patente: patente,
          alias: alias,
        );
    await _reload();
  }

  Future<void> removeVehicle(String vehicleId) async {
    await ref.read(documentsRepositoryProvider).removeVehicle(vehicleId);
    await _reload();
  }

  Future<void> saveDocument({
    required DocKind kind,
    String? vehicleId,
    required String sourcePath,
  }) async {
    await ref.read(documentsRepositoryProvider).saveDocument(
          kind: kind,
          vehicleId: vehicleId,
          sourcePath: sourcePath,
        );
    await _reload();
  }

  Future<void> deleteDocument(String slotId) async {
    await ref.read(documentsRepositoryProvider).deleteDocument(slotId);
    await _reload();
  }
}

/// Patentes aseguradas del cliente (cache de Home) que todavía no están en
/// Documentación. Atajo para sumar un vehículo sin tipear la patente.
@riverpod
List<VehicleSuggestion> vehicleSuggestions(Ref ref) {
  final home = ref.watch(homeControllerProvider).valueOrNull;
  final docs = ref.watch(documentsControllerProvider).valueOrNull;
  if (home == null || docs == null) return const [];

  final yaCargadas = {
    for (final s in docs.vehicles) s.vehicle.patente.toUpperCase(),
  };

  final candidatas = <String, String>{}; // patente → label
  for (final p in home.polizasPropias) {
    // Sin patente no hay atajo que ofrecer (dato real puede no traerla).
    final patente = p.patente;
    if (patente == null) continue;
    candidatas[patente.toUpperCase()] = p.label;
  }
  for (final s in home.riesgosCompartidos) {
    candidatas.putIfAbsent(s.patente.toUpperCase(), () => s.label);
  }

  return [
    for (final e in candidatas.entries)
      if (!yaCargadas.contains(e.key))
        VehicleSuggestion(patente: e.key, label: e.value),
  ];
}
