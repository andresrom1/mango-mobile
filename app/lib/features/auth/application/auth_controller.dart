import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/storage/secure_token_store.dart';
import '../../home/application/policy_document_messaging.dart';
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
        final user = AuthUser.fromJson(snapshot['user'] as Map<String, dynamic>);
        state = AuthAuthenticated(user: user);
        _subscribeAccountTopic(user);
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
    try {
      final String token = idToken ?? await _service.getFreshIdToken();
      debugPrint('[AuthController] calling /auth/session with token len=${token.length}');
      final result = await _api.session(token);
      debugPrint('[AuthController] /auth/session OK, user.id=${result.user.id}');
      await _persist(result.user, result.sanctumToken);
      state = AuthAuthenticated(user: result.user);
      _subscribeAccountTopic(result.user);
    } catch (e, st) {
      debugPrint('[AuthController] _exchangeSession failed: $e');
      debugPrint('$st');
      rethrow;
    }
  }

  Future<void> logout() async {
    final current = state;
    if (current is AuthAuthenticated) {
      _unsubscribeAccountTopic(current.user);
    }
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

  /// Suscribe al topic FCM `account-{id}` para recibir el push "documento
  /// nuevo" (doc v3 §3). Best-effort: sin id (cache vieja) o sin Firebase
  /// (tests) no hace nada y no rompe el login.
  void _subscribeAccountTopic(AuthUser user) {
    final id = user.id;
    if (id == null) return;
    unawaited(subscribeToAccountTopic(id).catchError((_) {}));
  }

  void _unsubscribeAccountTopic(AuthUser user) {
    final id = user.id;
    if (id == null) return;
    unawaited(unsubscribeFromAccountTopic(id).catchError((_) {}));
  }

  /// Lo invoca el interceptor cuando la sesión expiró sin posibilidad de refresh.
  void markLoggedOut() {
    state = const AuthUnauthenticated();
    unawaited(_store.clear());
  }

  Future<void> _persist(AuthUser user, String token) async {
    await _store.writeToken(token);
    await _writeSnapshot(user);
  }

  Future<void> _writeSnapshot(AuthUser user) {
    return _store.writeSnapshot({
      'user': {
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'avatar_url': user.avatarUrl,
      },
    });
  }
}
