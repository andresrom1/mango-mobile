/// Configuración por entorno. El backend (workflow-assistant) expone las rutas
/// mobile bajo `/api/mobile/v1/`.
///
/// La base URL se puede sobreescribir en tiempo de compilación:
///   flutter run --dart-define=MANGO_API_BASE_URL=https://api.tudominio.com
///
/// Default: `10.0.2.2` es el host loopback del emulador Android (apunta al
/// localhost de la máquina). En iOS Simulator usar `127.0.0.1`.
abstract final class EnvConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'MANGO_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  /// Prefijo de las rutas mobile en el backend.
  static const String apiPrefix = '/api/mobile/v1';

  /// URL completa base para las llamadas mobile.
  static String get mobileApiUrl => '$apiBaseUrl$apiPrefix';
}
