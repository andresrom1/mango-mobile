/// Configuración por entorno. El backend (workflow-assistant) expone las rutas
/// mobile bajo `/api/mobile/v1/`.
///
/// La base URL se puede sobreescribir en tiempo de compilación:
///   flutter run --dart-define=MANGO_API_BASE_URL=http://otra-ip:puerto
///
/// Default: túnel ngrok del backend de dev (Andrés). Sirve desde cualquier red
/// (datos móviles incluidos), así los links compartidos (tracking, invitaciones)
/// abren fuera de la WiFi. Para LAN directa: `--dart-define=MANGO_API_BASE_URL=http://192.168.0.15:8001`.
/// Para emulador Android: `http://10.0.2.2:8001`; iOS Simulator: `http://127.0.0.1:8001`.
abstract final class EnvConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'MANGO_API_BASE_URL',
    defaultValue: 'https://uningested-danial-tumulose.ngrok-free.dev',
  );

  /// Prefijo de las rutas mobile en el backend.
  static const String apiPrefix = '/api/mobile/v1';

  /// URL completa base para las llamadas mobile.
  static String get mobileApiUrl => '$apiBaseUrl$apiPrefix';

  /// URL pública de la app para "Compartir MANGO" (feature 4.7). Lleva un UTM
  /// **genérico** (`utm_source=app_share`): permite medir en agregado cuántas
  /// instalaciones vienen del share, sin identificar al que comparte ni al
  /// destinatario (medición de canal, no por usuario).
  ///
  /// El dominio es **placeholder** — el definitivo no está decidido (candidatos:
  /// mangobroker.com.ar / mangoseguros.com.ar). Sobreescribible al compilar:
  ///   flutter run --dart-define=MANGO_SHARE_URL=https://dominio-real/?utm_source=app_share
  static const String appShareUrl = String.fromEnvironment(
    'MANGO_SHARE_URL',
    defaultValue: 'https://mangobroker.com.ar/?utm_source=app_share',
  );

  /// Headers por defecto de todos los clientes HTTP. El
  /// `ngrok-skip-browser-warning` evita la página interstitial de aviso que
  /// ngrok free intercala a clientes "tipo browser" (rompería el parseo JSON);
  /// es inofensivo contra un backend que no sea ngrok.
  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  };
}
