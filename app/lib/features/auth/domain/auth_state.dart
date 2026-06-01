import 'auth_user.dart';

/// Estado global de autenticación que dirige la navegación (ver router guards).
sealed class AuthState {
  const AuthState();
}

/// Estado inicial: todavía no sabemos si hay sesión (se muestra el splash).
class AuthUnknown extends AuthState {
  const AuthUnknown();
}

/// No hay sesión → pantalla de login.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Hay sesión OAuth + Sanctum token. La identidad es el email verificado por
/// OAuth; el tomador (si existe) se resuelve por email en el backend. No hay
/// paso de vinculación: toda cuenta autenticada entra a la app.
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.user});

  final AuthUser user;

  AuthAuthenticated copyWith({AuthUser? user}) {
    return AuthAuthenticated(user: user ?? this.user);
  }
}
