import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/application/auth_controller.dart';
import '../../auth/domain/auth_state.dart';
import '../../home/data/home_cache.dart';
import '../domain/document_kind.dart';

part 'documents_repository.g.dart';

/// Persistencia de Documentación Digital (Fase 5): metadata en drift +
/// binarios en el filesystem app-specific. 100% local, sin backend, sin sync.
///
/// Los archivos viven en `<appDocs>/documents/` — un directorio privado de la
/// app que NO aparece en la galería ni en el MediaStore. El cliente es el único
/// responsable de mantenerlos al día (spec v2 §4.1).
class DocumentsRepository {
  DocumentsRepository({required this.db, required this.email});

  final MangoDatabase db;
  final String? email;

  bool get hasSession => email != null;

  // ── Vehículos ────────────────────────────────────────────────────

  Future<List<DocumentVehicleRow>> vehicles() async {
    if (email == null) return const [];
    return db.fetchDocumentVehicles(email!);
  }

  Future<void> addVehicle({required String patente, String? alias}) async {
    if (email == null) return;
    final trimmedAlias = alias?.trim();
    await db.insertDocumentVehicle(
      DocumentVehiclesCompanion.insert(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        email: email!,
        patente: patente.trim().toUpperCase(),
        alias: Value(
          trimmedAlias == null || trimmedAlias.isEmpty ? null : trimmedAlias,
        ),
        createdAt: DateTime.now(),
      ),
    );
  }

  /// Borra el vehículo, sus filas de slots y los binarios en disco.
  Future<void> removeVehicle(String vehicleId) async {
    final dir = await _docsDir();
    for (final slot in await slots()) {
      if (slot.vehicleId == vehicleId) {
        await _deleteFile(dir, slot.filename);
      }
    }
    await db.deleteDocumentVehicle(vehicleId);
  }

  // ── Slots ────────────────────────────────────────────────────────

  Future<List<DocumentSlotRow>> slots() async {
    if (email == null) return const [];
    return db.fetchDocumentSlots(email!);
  }

  /// Construye el [slotId] sintético y único. Personal lleva el email para no
  /// colisionar entre cuentas; los del auto cuelgan del id (ya único) del auto.
  String slotIdFor(DocKind kind, {String? vehicleId}) {
    if (kind.isPersonal) return '$email::personal::${kind.name}';
    return '$vehicleId::${kind.name}';
  }

  /// Copia el archivo elegido al storage de la app y registra la metadata.
  /// Si el slot ya tenía un archivo con otra extensión, borra el viejo.
  Future<void> saveDocument({
    required DocKind kind,
    String? vehicleId,
    required String sourcePath,
  }) async {
    if (email == null) return;
    final slotId = slotIdFor(kind, vehicleId: vehicleId);
    final ext = p.extension(sourcePath).replaceFirst('.', '').toLowerCase();
    final filename = '${_sanitize(slotId)}.$ext';
    final dir = await _docsDir();

    // Si había un binario con otro nombre (extensión distinta), lo limpiamos.
    final existing = await _slotRow(slotId);
    if (existing != null && existing.filename != filename) {
      await _deleteFile(dir, existing.filename);
    }

    await File(sourcePath).copy(p.join(dir.path, filename));

    await db.upsertDocumentSlot(
      DocumentSlotsCompanion.insert(
        slotId: slotId,
        email: email!,
        vehicleId: Value(kind.isPersonal ? null : vehicleId),
        kind: kind.name,
        filename: filename,
        mimeType: _mimeFor(ext),
        capturedAt: DateTime.now(),
      ),
    );
  }

  Future<void> deleteDocument(String slotId) async {
    final row = await _slotRow(slotId);
    if (row != null) {
      await _deleteFile(await _docsDir(), row.filename);
    }
    await db.deleteDocumentSlot(slotId);
  }

  /// Borra TODA la documentación de la cuenta activa: binarios en disco y filas
  /// en drift (slots y vehículos).
  ///
  /// Solo la usa el borrado de cuenta. El logout deliberadamente no la llama:
  /// los documentos son del usuario y sobreviven a cerrar sesión (Fase 5); acá,
  /// en cambio, la cuenta deja de existir y no queda a quién pertenecerle.
  Future<void> wipeForCurrentAccount() async {
    if (email == null) return;
    final dir = await _docsDir();
    for (final slot in await slots()) {
      await _deleteFile(dir, slot.filename);
    }
    await db.deleteDocumentsForEmail(email!);
  }

  /// Path absoluto del binario de un slot guardado.
  Future<String> filePathFor(DocumentSlotRow row) async {
    final dir = await _docsDir();
    return p.join(dir.path, row.filename);
  }

  /// Tamaño en bytes del binario, o null si el archivo ya no existe.
  Future<int?> sizeOf(DocumentSlotRow row) async {
    final file = File(await filePathFor(row));
    return file.existsSync() ? file.length() : null;
  }

  // ── Internos ─────────────────────────────────────────────────────

  Future<DocumentSlotRow?> _slotRow(String slotId) async {
    final all = await slots();
    for (final s in all) {
      if (s.slotId == slotId) return s;
    }
    return null;
  }

  Future<Directory> _docsDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'documents'));
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  Future<void> _deleteFile(Directory dir, String filename) async {
    final file = File(p.join(dir.path, filename));
    if (file.existsSync()) await file.delete();
  }

  /// Mapea slotId a un nombre de archivo seguro (sin `:`, `@`, etc.).
  static String _sanitize(String slotId) =>
      slotId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');

  static String _mimeFor(String ext) => switch (ext) {
        'pdf' => 'application/pdf',
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'heic' => 'image/heic',
        'webp' => 'image/webp',
        _ => 'application/octet-stream',
      };
}

@Riverpod(keepAlive: true)
DocumentsRepository documentsRepository(Ref ref) {
  final auth = ref.watch(authControllerProvider);
  final email = auth is AuthAuthenticated ? auth.user.email : null;
  return DocumentsRepository(
    db: ref.watch(mangoDatabaseProvider),
    email: email,
  );
}
