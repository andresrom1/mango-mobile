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

@DriftDatabase(tables: [HomeSnapshots])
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
  int get schemaVersion => 1;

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
}

@Riverpod(keepAlive: true)
MangoDatabase mangoDatabase(Ref ref) {
  final db = MangoDatabase();
  ref.onDispose(db.close);
  return db;
}
