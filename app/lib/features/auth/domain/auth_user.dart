/// Usuario de la app, tal como lo devuelve el backend en `/auth/session`.
/// Los datos vienen 100% de Firebase (spec v2 §Autenticación).
class AuthUser {
  const AuthUser({required this.name, this.email, this.avatarUrl});

  final String name;
  final String? email;
  final String? avatarUrl;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      name: (json['name'] as String?) ?? 'Usuario MANGO',
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

/// Respuesta de `POST /auth/session`: token + user + estado de vinculación.
class SessionResult {
  const SessionResult({
    required this.sanctumToken,
    required this.user,
    required this.linked,
  });

  final String sanctumToken;
  final AuthUser user;
  final bool linked;

  factory SessionResult.fromJson(Map<String, dynamic> json) {
    return SessionResult(
      sanctumToken: json['sanctum_token'] as String,
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
      linked: (json['linked'] as bool?) ?? false,
    );
  }
}
