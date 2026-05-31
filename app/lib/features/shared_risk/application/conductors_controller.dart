import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/shared_risks_api.dart';
import '../domain/conductor.dart';

part 'conductors_controller.g.dart';

/// Gestión de conductores con acceso a un vehículo propio (lado titular).
///
/// Family por `polizaId`: cada pantalla de "Personas con acceso" maneja la
/// lista de su vehículo. Las acciones devuelven `null` si salió bien, o un
/// mensaje en voz de marca para snackbar.
@riverpod
class ConductorsController extends _$ConductorsController {
  /// Tope de conductores adicionales por vehículo (espeja el backend).
  static const int maxConductores = 2;

  @override
  Future<List<Conductor>> build(int polizaId) async {
    return ref.read(sharedRisksApiProvider).listConductores(polizaId);
  }

  bool get _atLimit => (state.valueOrNull?.length ?? 0) >= maxConductores;

  Future<String?> invitar({required String name, required String email}) async {
    if (name.trim().isEmpty) return 'Completá el nombre.';
    if (!_isValidEmail(email)) return 'Revisá el email, no parece válido.';
    if (_atLimit) {
      return 'Ya llegaste al máximo de $maxConductores personas para este vehículo.';
    }
    return _mutate(() async {
      await ref.read(sharedRisksApiProvider).invitar(
            polizaId: polizaId,
            email: email.trim(),
            name: name.trim(),
          );
    });
  }

  Future<String?> revocar(int conductorId) {
    return _mutate(() async {
      await ref.read(sharedRisksApiProvider).revocar(polizaId, conductorId);
    });
  }

  /// Corre [op] y recarga la lista del vehículo.
  Future<String?> _mutate(Future<void> Function() op) async {
    try {
      await op();
      final fresh =
          await ref.read(sharedRisksApiProvider).listConductores(polizaId);
      state = AsyncData(fresh);
      return null;
    } on DioException catch (e) {
      return _humanError(e);
    } on Object {
      return 'Algo se cortó. Probá de nuevo.';
    }
  }

  static bool _isValidEmail(String email) {
    final e = email.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e);
  }

  String _humanError(DioException e) {
    final code = e.response?.statusCode;
    if (code == 429) return 'Esperá un momento antes de reintentar.';
    final body = e.response?.data;
    if ((code == 422 || code == 403 || code == 404) &&
        body is Map &&
        body['message'] is String) {
      return body['message'] as String;
    }
    return 'Algo se cortó. Probá de nuevo.';
  }
}
