import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/storage/secure_token_store.dart';
import '../../home/data/polizas_repository.dart';
import '../data/auth_api.dart';
import '../domain/auth_state.dart';
import '../domain/auth_user.dart';
import 'auth_service.dart';

part 'auth_controller.g.dart';

/// Orquesta la autenticación: login OAuth → token exchange → vinculación →
/// logout, y restaura la sesión al arrancar. El estado dirige la navegación.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  AuthState build() {
    // Arranca en "desconocido" (splash) y resuelve la sesión en background.
    unawaited(_bootstrap());
    return const AuthUnknown();
  }

  AuthService get _service => ref.read(authServiceProvider);
  AuthApi get _api => ref.read(authApiProvider);
  SecureTokenStore get _store => ref.read(secureTokenStoreProvider);

  /// Decide el estado inicial. Restaura optimista desde cache (offline-ok) y
  /// refresca en background; si no hay cache pero Firebase tiene sesión, hace
  /// el intercambio; si no, queda deslogueado. Cualquier error termina en
  /// `Unauthenticated` para no dejar la app colgada en el splash.
  Future<void> _bootstrap() async {
    try {
      final token = await _store.readToken();
      final snapshot = await _store.readSnapshot();

      if (token != null && snapshot != null) {
        state = AuthAuthenticated(
          user: AuthUser.fromJson(snapshot['user'] as Map<String, dynamic>),
          linked: (snapshot['linked'] as bool?) ?? false,
        );
        unawaited(_refreshInBackground());
        return;
      }

      if (_service.currentUser != null) {
        try {
          await _exchangeSession();
          return;
        } catch (_) {
          // Sin red o token Firebase revocado → pedir login de nuevo.
        }
      }
    } catch (_) {
      // Storage roto / plataforma no disponible (tests) → al login.
    }

    state = const AuthUnauthenticated();
  }

  Future<void> _refreshInBackground() async {
    if (_service.currentUser == null) return;
    try {
      await _exchangeSession();
    } catch (_) {
      // Mantenemos el estado optimista restaurado desde cache.
    }
  }

  /// Login con Google. Lanza [AuthException] que la pantalla muestra.
  Future<void> signInWithGoogle() => _login(_service.signInWithGoogle);

  /// Login con Apple. Lanza [AuthException] (incluye el caso de email relay).
  Future<void> signInWithApple() => _login(_service.signInWithApple);

  Future<void> _login(Future<String> Function() obtainIdToken) async {
    final String idToken = await obtainIdToken();
    await _exchangeSession(idToken: idToken);
  }

  Future<void> _exchangeSession({String? idToken}) async {
    final String token = idToken ?? await _service.getFreshIdToken();
    final result = await _api.session(token);
    await _persist(result.user, result.linked, result.sanctumToken);
    state = AuthAuthenticated(user: result.user, linked: result.linked);
  }

  /// Vinculación de identidad: declara el DNI. Lanza [AuthException] si falla.
  Future<void> submitDni(String dni) async {
    final bool linked = await _api.link(dni);
    if (linked && state is AuthAuthenticated) {
      final current = state as AuthAuthenticated;
      state = current.copyWith(linked: true);
      await _writeSnapshot(current.user, true);
    }
  }

  Future<void> logout() async {
    await _api.logout();
    await _service.signOut();
    await _store.clear();
    // Limpia el cache offline de la Home — Fase 3.
    try {
      await ref.read(polizasRepositoryProvider).clearCache();
    } catch (_) {
      // Si drift no inicializó (p. ej. tests), seguimos.
    }
    state = const AuthUnauthenticated();
  }

  /// Lo invoca el interceptor cuando la sesión expiró sin posibilidad de refresh.
  void markLoggedOut() {
    state = const AuthUnauthenticated();
    unawaited(_store.clear());
  }

  Future<void> _persist(AuthUser user, bool linked, String token) async {
    await _store.writeToken(token);
    await _writeSnapshot(user, linked);
  }

  Future<void> _writeSnapshot(AuthUser user, bool linked) {
    return _store.writeSnapshot({
      'user': {'name': user.name, 'email': user.email, 'avatar_url': user.avatarUrl},
      'linked': linked,
    });
  }
}
