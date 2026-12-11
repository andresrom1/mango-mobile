import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/storage/secure_token_store.dart';
import '../../claim/data/claim_lock_store.dart';
import '../../documents/data/documents_repository.dart';
import '../../emergency/application/location_tracker.dart';
import '../../emergency/data/active_tracking_store.dart';
import '../../emergency/data/emergency_api.dart';
import '../../home/application/policy_document_messaging.dart';
import '../../home/data/polizas_repository.dart';
import '../../weather/data/acp_history_store.dart';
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

  final _documentMessaging = PolicyDocumentMessaging();
  int _sessionGeneration = 0;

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
        _registerDocumentMessaging();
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
    final generation = _sessionGeneration;
    final token = idToken ?? await _service.getFreshIdToken();
    final result = await _api.session(token);
    if (generation != _sessionGeneration) return;
    await _persist(result.user, result.sanctumToken);
    if (generation != _sessionGeneration) return;
    state = AuthAuthenticated(user: result.user);
    _registerDocumentMessaging();
  }

  Future<void> logout() async {
    final current = state;
    _sessionGeneration++;
    await _stopTracking(current, revoke: true);
    await _documentMessaging.clear(unregister: _api.unregisterNotificationInstallation);
    await _api.logout();
    await _clearCredentials();
    // Limpia el cache offline de la Home — Fase 3.
    try {
      await ref.read(polizasRepositoryProvider).clearCache();
    } catch (_) {
      // Si drift no inicializó (p. ej. tests), seguimos.
    }
    state = const AuthUnauthenticated();
  }

  /// Borra la cuenta: primero en el backend, después todo rastro local.
  ///
  /// El orden importa. Si el backend falla, se propaga el error y NO se toca
  /// nada del dispositivo: dejar al usuario con la app vacía y la cuenta viva
  /// sería lo peor de los dos mundos. La confirmación la maneja la pantalla.
  ///
  /// Lo local se limpia más a fondo que en [logout], que a propósito conserva
  /// los documentos: acá la cuenta deja de existir y no queda dueño.
  Future<void> deleteAccount() async {
    final current = state;

    await _api.deleteAccount();

    _sessionGeneration++;
    await _stopTracking(current);
    await _documentMessaging.clear();
    await _clearCredentials();

    // Best-effort de acá en adelante: la cuenta ya no existe en el backend, así
    // que un tropiezo limpiando no puede dejar al usuario en un estado a medias.
    // El email se toma del estado previo porque los stores están scopeados por
    // cuenta y todavía no marcamos la sesión como cerrada.
    final email = current is AuthAuthenticated ? current.user.email : null;

    for (final wipe in <Future<void> Function()>[
      () => ref.read(polizasRepositoryProvider).clearCache(),
      () => ref.read(documentsRepositoryProvider).wipeForCurrentAccount(),
      if (email != null) ...[
        () => ClaimLockStore(email: email).clear(),
        () => ActiveTrackingStore(email: email).clearLocationConsent(),
      ],
      () async => (await AcpHistoryStore.open()).clear(),
    ]) {
      try {
        await wipe();
      } catch (_) {
        // drift/shared_prefs sin inicializar (p. ej. tests) o archivo ya borrado.
      }
    }

    state = const AuthUnauthenticated();
  }

  void _registerDocumentMessaging() {
    try {
      _documentMessaging.register(_api.registerNotificationInstallation);
    } on Object {
      // Firebase puede no estar inicializado en pruebas o builds locales.
    }
  }

  Future<void> _stopTracking(AuthState current, {bool revoke = false}) async {
    if (current is! AuthAuthenticated) return;
    try {
      await LocationTracker.stop();
    } on Object {
      // Los plugins de plataforma pueden no estar disponibles.
    }
    final email = current.user.email;
    if (email == null) return;
    final store = ActiveTrackingStore(email: email);
    try {
      final tracking = revoke ? await store.read() : null;
      await store.clear();
      if (tracking != null) {
        await ref.read(emergencyApiProvider).revokeTracking(tracking.token);
      }
    } on Object {
      // El enlace vence en el servidor aunque este cierre se haga sin red.
    }
  }

  Future<void> _clearCredentials() async {
    try {
      await _service.signOut();
    } on Object {
      // El token del backend ya fue invalidado. Limpiar también el cache local.
    }
    await _store.clear();
  }

  /// Lo invoca el interceptor cuando la sesión expiró sin posibilidad de refresh.
  void markLoggedOut() {
    final current = state;
    _sessionGeneration++;
    state = const AuthUnauthenticated();
    unawaited(_stopTracking(current));
    unawaited(_documentMessaging.clear());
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
