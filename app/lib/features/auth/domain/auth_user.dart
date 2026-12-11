/// Usuario de la app, tal como lo devuelve el backend en `/auth/session`.
/// Los datos vienen 100% de Firebase (spec v2 §Autenticación).
class AuthUser {
  const AuthUser({required this.name, this.id, this.email, this.avatarUrl});

  /// Id de la cuenta móvil en el backend. Puede faltar en cachés viejas.
  final int? id;
  final String name;
  final String? email;
  final String? avatarUrl;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as int?,
      name: (json['name'] as String?) ?? 'Usuario MANGO',
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

/// Respuesta de `POST /auth/session`: token + user.
class SessionResult {
  const SessionResult({required this.sanctumToken, required this.user});

  final String sanctumToken;
  final AuthUser user;

  factory SessionResult.fromJson(Map<String, dynamic> json) {
    return SessionResult(
      sanctumToken: json['sanctum_token'] as String,
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}
