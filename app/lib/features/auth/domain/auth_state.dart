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

/// Hay sesión OAuth + Sanctum token. `linked` indica si la cuenta ya está
/// vinculada a un tomador (Customer). Si no, hay que declarar el DNI.
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.user, required this.linked});

  final AuthUser user;
  final bool linked;

  AuthAuthenticated copyWith({AuthUser? user, bool? linked}) {
    return AuthAuthenticated(
      user: user ?? this.user,
      linked: linked ?? this.linked,
    );
  }
}
