import 'package:shared_preferences/shared_preferences.dart';

import '../domain/acp_payload.dart';

/// Preferencias de severidad del usuario para las alertas meteo.
///
/// El usuario elige qué severidades quiere que disparen notificación local
/// (4 switches en la pestaña Alertas). Default: Severe + Extreme prendidos —
/// coincide con el filtro del backend, que hoy solo reenvía esas dos.
///
/// Persistido en SharedPreferences para que el isolate de background de FCM
/// pueda leerlo sin Riverpod.
class WeatherPrefsStore {
  WeatherPrefsStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<WeatherPrefsStore> open() async =>
      WeatherPrefsStore(await SharedPreferences.getInstance());

  static const _consentKey = 'weather.locationConsent';

  bool get hasLocationConsent => _prefs.getBool(_consentKey) ?? false;

  Future<bool> acceptLocation() => _prefs.setBool(_consentKey, true);

  // FCM y la interfaz pueden tener caches de preferencias distintos.
  Future<void> reload() => _prefs.reload();

  static String _key(AcpSeverity s) => 'weather.severity.${s.name}';

  /// Default por severidad: solo Severe y Extreme arrancan prendidos.
  static bool _default(AcpSeverity s) =>
      s == AcpSeverity.severe || s == AcpSeverity.extreme;

  bool isEnabled(AcpSeverity severity) =>
      _prefs.getBool(_key(severity)) ?? _default(severity);

  Future<void> setEnabled(AcpSeverity severity, bool enabled) =>
      _prefs.setBool(_key(severity), enabled);

  /// Mapa completo de severidad→habilitada, para pintar la pantalla de config.
  Map<AcpSeverity, bool> all() => {
        for (final s in AcpSeverity.values) s: isEnabled(s),
      };
}
