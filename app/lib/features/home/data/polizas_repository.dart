import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/application/auth_controller.dart';
import '../../auth/domain/auth_state.dart';
import '../domain/home_bundle.dart';
import '../domain/policy_document.dart';
import 'home_cache.dart';
import 'polizas_api.dart';

part 'polizas_repository.g.dart';

/// Reconcilia red + cache offline para la Home.
///
/// El email del usuario logueado es la clave del snapshot — viene del
/// `AuthAuthenticated.user.email`. Si no hay email todavía (Apple relay
/// rechazado o sesión a medio armar) el cache no aplica y solo se va a red.
class PolizasRepository {
  PolizasRepository({
    required this.api,
    required this.db,
    required this.email,
  });

  final PolizasApi api;
  final MangoDatabase db;
  final String? email;

  /// Lee el cache si existe. No falla nunca — devuelve null si está vacío.
  Future<HomeBundle?> readCache() async {
    if (email == null) return null;
    return db.readHomeSnapshot(email!);
  }

  /// Trae fresco de red y persiste en cache antes de devolver.
  Future<HomeBundle> fetchFresh() async {
    final bundle = await api.fetchHome();
    if (email != null) {
      await db.writeHomeSnapshot(email!, bundle);
    }
    return bundle;
  }

  /// Documentos de una póliza. Va siempre a red: las URLs firmadas expiran
  /// (~15 min) y no tiene sentido cachearlas (doc v3 §1.3).
  Future<List<PolicyDocument>> getDocumentos(int polizaId) =>
      api.fetchDocumentos(polizaId);

  /// Limpia el cache local — invocar al cerrar sesión.
  Future<void> clearCache() => db.clearHomeSnapshots();
}

@Riverpod(keepAlive: true)
PolizasRepository polizasRepository(Ref ref) {
  final auth = ref.watch(authControllerProvider);
  final email = auth is AuthAuthenticated ? auth.user.email : null;
  return PolizasRepository(
    api: ref.watch(polizasApiProvider),
    db: ref.watch(mangoDatabaseProvider),
    email: email,
  );
}
