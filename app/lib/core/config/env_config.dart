/// Configuración por entorno. El backend (workflow-assistant) expone las rutas
/// mobile bajo `/api/mobile/v1/`.
///
/// La base URL se puede sobreescribir en tiempo de compilación:
///   flutter run --dart-define=MANGO_API_BASE_URL=http://otra-ip:puerto
///
/// Default: IP LAN de la PC de dev (Andrés). Pensado para device físico en la
/// misma red WiFi. Si la IP DHCP rota, actualizar acá o pasar --dart-define.
/// Para emulador Android usar `http://10.0.2.2:8001`; iOS Simulator, `http://127.0.0.1:8001`.
abstract final class EnvConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'MANGO_API_BASE_URL',
    defaultValue: 'http://192.168.0.15:8001',
  );

  /// Prefijo de las rutas mobile en el backend.
  static const String apiPrefix = '/api/mobile/v1';

  /// URL completa base para las llamadas mobile.
  static String get mobileApiUrl => '$apiBaseUrl$apiPrefix';
}
