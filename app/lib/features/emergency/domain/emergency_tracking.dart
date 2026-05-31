/// Tracking en tiempo real del Estado 2 ("Necesito que vengas") — spec v2 §4.3.
///
/// Lo crea el backend al postear `POST /emergencia/notificar { estado: 2 }`.
/// Una sola clase tipada por entidad — sin DTO (regla global).
///
/// Decisión de seguridad C: el [token] viaja en la [trackingUrl] pública que se
/// comparte con los contactos (solo lectura). El [updateSecret] **nunca sale del
/// device**: es la única llave para postear posición (PATCH .../posicion), y se
/// le pasa al isolate del foreground service como parámetro de arranque.
class EmergencyTracking {
  const EmergencyTracking({
    required this.token,
    required this.trackingUrl,
    required this.updateSecret,
    required this.expiresAt,
  });

  final String token;
  final String trackingUrl;
  final String updateSecret;
  final DateTime expiresAt;

  bool isExpired({DateTime? now}) =>
      !(now ?? DateTime.now()).isBefore(expiresAt);

  factory EmergencyTracking.fromJson(Map<String, dynamic> json) {
    return EmergencyTracking(
      token: json['token'] as String,
      trackingUrl: json['tracking_url'] as String,
      updateSecret: json['update_secret'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );
  }

  /// Para persistir el tracking activo localmente (restaurar al reabrir la app).
  Map<String, dynamic> toJson() => {
        'token': token,
        'tracking_url': trackingUrl,
        'update_secret': updateSecret,
        'expires_at': expiresAt.toIso8601String(),
      };
}
