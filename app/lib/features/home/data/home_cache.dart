import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/home_bundle.dart';

part 'home_cache.g.dart';

/// Snapshot del último `GET /polizas` por email.
///
/// Granularidad: blob JSON único por usuario (no normalizamos columnas).
/// Para Fase 3 el cache es read-only — la app no escribe pólizas — así que
/// no necesitamos queries complejas. Cuando Fase 8 (recordatorios) sume
/// estado mutable propio, ese feature va a abrir su propia tabla.
@DataClassName('HomeSnapshotRow')
class HomeSnapshots extends Table {
  TextColumn get email => text()();
  TextColumn get payload => text()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {email};
}

/// Vehículo cargado por el cliente en Documentación Digital (Fase 5).
///
/// Los vehículos son 100% locales y los administra el cliente (propios o
/// prestados) — no se derivan del backend, así que no existe el problema del
/// "huérfano" cuando un Risk se revoca. Se scopean por [email] para que dos
/// cuentas en el mismo device no compartan documentos.
@DataClassName('DocumentVehicleRow')
class DocumentVehicles extends Table {
  TextColumn get id => text()(); // id local (microsegundos), único global
  TextColumn get email => text()();
  TextColumn get patente => text()();
  TextColumn get alias => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Metadata de un documento guardado en un slot (Fase 5). El binario vive en
/// el filesystem app-specific; acá solo guardamos cómo encontrarlo.
///
/// [slotId] es sintético y único: `"<email>::personal::<kind>"` para los slots
/// personales (licencia) o `"<vehicleId>::<kind>"` para los del vehículo.
@DataClassName('DocumentSlotRow')
class DocumentSlots extends Table {
  TextColumn get slotId => text()();
  TextColumn get email => text()();
  TextColumn get vehicleId => text().nullable()(); // null = slot personal
  TextColumn get kind => text()();
  TextColumn get filename => text()();
  TextColumn get mimeType => text()();
  DateTimeColumn get capturedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {slotId};
}

@DriftDatabase(tables: [HomeSnapshots, DocumentVehicles, DocumentSlots])
class MangoDatabase extends _$MangoDatabase {
  MangoDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'mango_local.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // v1 → v2: tablas de Documentación Digital (Fase 5).
          if (from < 2) {
            await m.createTable(documentVehicles);
            await m.createTable(documentSlots);
          }
        },
      );

  Future<HomeBundle?> readHomeSnapshot(String email) async {
    final row = await (select(homeSnapshots)
          ..where((t) => t.email.equals(email)))
        .getSingleOrNull();
    if (row == null) return null;
    return HomeBundle.fromCacheBlob(row.payload);
  }

  Future<void> writeHomeSnapshot(String email, HomeBundle bundle) {
    return into(homeSnapshots).insertOnConflictUpdate(
      HomeSnapshotsCompanion.insert(
        email: email,
        payload: bundle.toCacheBlob(),
        fetchedAt: DateTime.now(),
      ),
    );
  }

  Future<void> clearHomeSnapshots() => delete(homeSnapshots).go();

  // ── Documentación Digital (Fase 5) ───────────────────────────────

  Future<List<DocumentVehicleRow>> fetchDocumentVehicles(String email) {
    return (select(documentVehicles)
          ..where((t) => t.email.equals(email))
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
        .get();
  }

  Future<void> insertDocumentVehicle(DocumentVehiclesCompanion vehicle) {
    return into(documentVehicles).insert(vehicle);
  }

  /// Borra el vehículo y todas sus filas de slots (el repo borra los binarios).
  Future<void> deleteDocumentVehicle(String id) async {
    await (delete(documentSlots)..where((t) => t.vehicleId.equals(id))).go();
    await (delete(documentVehicles)..where((t) => t.id.equals(id))).go();
  }

  Future<List<DocumentSlotRow>> fetchDocumentSlots(String email) {
    return (select(documentSlots)..where((t) => t.email.equals(email))).get();
  }

  Future<void> upsertDocumentSlot(DocumentSlotsCompanion slot) {
    return into(documentSlots).insertOnConflictUpdate(slot);
  }

  Future<void> deleteDocumentSlot(String slotId) {
    return (delete(documentSlots)..where((t) => t.slotId.equals(slotId))).go();
  }

  /// Borra toda la documentación de una cuenta (slots + vehículos). La usa el
  /// borrado de cuenta; los binarios los borra el repo, que es el que sabe del
  /// filesystem. El logout NO pasa por acá: los documentos son del usuario y
  /// sobreviven a cerrar sesión (Fase 5).
  Future<void> deleteDocumentsForEmail(String email) async {
    await (delete(documentSlots)..where((t) => t.email.equals(email))).go();
    await (delete(documentVehicles)..where((t) => t.email.equals(email))).go();
  }
}

@Riverpod(keepAlive: true)
MangoDatabase mangoDatabase(Ref ref) {
  final db = MangoDatabase();
  ref.onDispose(db.close);
  return db;
}
