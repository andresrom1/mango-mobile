import 'dart:async';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/application/auth_controller.dart';
import '../../auth/domain/auth_state.dart';
import '../../home/application/home_controller.dart';
import '../../home/domain/pas.dart';
import '../data/claim_api.dart';
import '../data/claim_lock_store.dart';
import 'claim_state.dart';

part 'claim_controller.g.dart';

/// Controla el flujo de "Tuve un Siniestro" (spec v2 §4.2).
///
/// Estado A → submitting → Estado B (lock 48hs) → Estado A automático al
/// expirar.
///
/// Sin PAS: hay dos casos distintos.
///  - **Proactivo** (build): si el Home no conoce ningún PAS, arrancamos en
///    Estado "sin PAS" con el copy de marca y sin slider; el 911 sigue visible.
///  - **Al avisar** (submit): si el Home conocía un PAS (Estado A con botón de
///    llamada) pero el backend responde 422 `NO_PAS_ASSIGNED`, NO mutamos en
///    silencio: nos quedamos en Estado A, mostramos el error y conservamos el
///    botón "Llamar a {PAS}". Nunca fallar en silencio (regla del repo).
@Riverpod(keepAlive: true)
class ClaimController extends _$ClaimController {
  @override
  Future<ClaimState> build() async {
    final email = _email();
    if (email == null) {
      return const ClaimNoPas();
    }

    // 1) Si hay lock vigente, Estado B con el PAS cacheado en el lock.
    final lock = await ClaimLockStore(email: email).read();
    if (lock != null) {
      return ClaimNotified(report: lock);
    }

    // 2) Estado A: PAS resuelto desde el cache de Home (sin llamada extra).
    final pas = _pasFromHome();
    if (pas == null) {
      return const ClaimNoPas();
    }
    return ClaimInitial(pas: pas);
  }

  /// Dispara `POST /siniestro`. Maneja transición A → submitting → B.
  /// Si falla, deja el estado en A con el último error en `lastError`.
  Future<void> submit() async {
    final current = state.valueOrNull;
    if (current is! ClaimInitial) return; // sin PAS o ya notificado: noop

    state = AsyncData(ClaimSubmitting(pas: current.pas));

    try {
      final api = ref.read(claimApiProvider);
      final report = await api.reportClaim();

      final email = _email();
      if (email != null) {
        await ClaimLockStore(email: email).write(report);
      }
      state = AsyncData(ClaimNotified(report: report));
    } on DioException catch (e) {
      // Cualquier fallo (incluido 422 NO_PAS_ASSIGNED) vuelve a Estado A con el
      // error a la vista. NO mutamos a "sin PAS" en silencio: el aviso falló y
      // el usuario tiene que enterarse, conservando el botón para llamar al PAS
      // que el Home sí conoce.
      state = AsyncData(
        ClaimInitial(pas: current.pas, lastError: _humanError(e)),
      );
    } catch (_) {
      state = AsyncData(
        ClaimInitial(pas: current.pas, lastError: 'Algo se cortó. Probá de nuevo.'),
      );
    }
  }

  /// Borra el lock manualmente. Útil para QA y tests; no se invoca desde UI.
  Future<void> reset() async {
    final email = _email();
    if (email != null) {
      await ClaimLockStore(email: email).clear();
    }
    ref.invalidateSelf();
  }

  /// Re-evalúa el estado (p. ej. al resume de la app: el lock pudo expirar).
  void refresh() => ref.invalidateSelf();

  String? _email() {
    final auth = ref.read(authControllerProvider);
    return auth is AuthAuthenticated ? auth.user.email : null;
  }

  Pas? _pasFromHome() {
    final bundle = ref.read(homeControllerProvider).valueOrNull;
    return bundle?.pas;
  }

  String _humanError(DioException e) {
    final code = e.response?.statusCode;
    if (code == 429) {
      return 'Esperá un momento antes de reintentar.';
    }
    if (code == 422) {
      final body = e.response?.data;
      if (body is Map && body['code'] == 'NO_PAS_ASSIGNED') {
        return 'No pudimos avisar automáticamente a tu Productor. '
            'Llamalo con el botón de abajo o, si es urgente, al 911.';
      }
    }
    return 'No pudimos enviar el aviso. Probá de nuevo.';
  }
}
