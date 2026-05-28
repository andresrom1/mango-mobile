/// Tipos de error de autenticación, para mostrar mensajes en voz de marca
/// (vos/te, sin jerga técnica) y nunca tragarse el error en silencio.
enum AuthErrorKind {
  /// El usuario canceló el diálogo de login.
  cancelled,

  /// Apple con "Ocultar mi correo": no podemos identificar al tomador.
  appleRelayEmail,

  /// El backend no pudo vincular los datos (DNI/email no matchean).
  linkFailed,

  /// Problema de red / backend no disponible.
  network,

  /// Cualquier otro error inesperado.
  unknown,
}

class AuthException implements Exception {
  const AuthException(this.kind, [this.detail]);

  final AuthErrorKind kind;
  final String? detail;

  /// Mensaje listo para mostrar al usuario, en voz de marca.
  String get message => switch (kind) {
    AuthErrorKind.cancelled => 'Cancelaste el inicio de sesión.',
    AuthErrorKind.appleRelayEmail =>
      'Necesitamos tu correo real para identificarte. Iniciá sesión con Google, '
          'o volvé a entrar con Apple sin ocultar el correo.',
    AuthErrorKind.linkFailed =>
      'No pudimos vincular tus datos. Contactá a tu productor para resolverlo.',
    AuthErrorKind.network => 'No pudimos conectarnos. Revisá tu conexión e intentá de nuevo.',
    AuthErrorKind.unknown => 'Algo salió mal. Intentá de nuevo en un momento.',
  };

  @override
  String toString() => 'AuthException($kind${detail != null ? ': $detail' : ''})';
}
