import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'weather_permission_controller.g.dart';

/// Estado del permiso de ubicación para el feature 4.4.
///
/// El push silencioso llega con la app cerrada/en background, así que el
/// point-in-polygon necesita leer el GPS desde el isolate de FCM — eso requiere
/// permiso de ubicación **en background** ("Permitir todo el tiempo"). Con solo
/// "mientras la app está en uso" el aviso no dispara salvo con la app abierta.
enum WeatherLocationStatus {
  /// Aún no se consultó.
  unknown,

  /// El servicio de ubicación del sistema (GPS) está apagado.
  serviceDisabled,

  /// Sin permiso. Se puede volver a pedir.
  denied,

  /// Denegado permanentemente: hay que ir a Ajustes.
  permanentlyDenied,

  /// Concedido solo en primer plano. La feature funciona a medias (solo con la
  /// app abierta). Hay que escalar a "todo el tiempo".
  whileInUseOnly,

  /// Concedido en background ("todo el tiempo"). Estado ideal.
  granted;

  /// True si la feature puede operar con la app cerrada (caso real del push).
  bool get isUsable => this == WeatherLocationStatus.granted;
}

/// Lee y solicita el permiso de ubicación necesario para las alertas meteo.
@Riverpod(keepAlive: true)
class WeatherPermissionController extends _$WeatherPermissionController {
  @override
  Future<WeatherLocationStatus> build() => _check();

  /// Relee el estado actual sin pedir nada (p. ej. al volver de Ajustes).
  Future<void> refresh() async {
    state = AsyncData(await _check());
  }

  /// Solicita el permiso de forma escalonada: primero foreground, después
  /// background. Devuelve el estado resultante y actualiza el provider.
  Future<WeatherLocationStatus> request() async {
    if (!await Permission.location.serviceStatus.isEnabled) {
      final s = WeatherLocationStatus.serviceDisabled;
      state = AsyncData(s);
      return s;
    }

    final fg = await Permission.location.request();
    if (fg.isPermanentlyDenied) {
      const s = WeatherLocationStatus.permanentlyDenied;
      state = const AsyncData(s);
      return s;
    }
    if (!fg.isGranted) {
      const s = WeatherLocationStatus.denied;
      state = const AsyncData(s);
      return s;
    }

    // Foreground OK → escalar a background. En Android 11+ esto puede mandar al
    // usuario a Ajustes; si no concede, queda en whileInUseOnly.
    final bg = await Permission.locationAlways.request();
    final s = bg.isGranted
        ? WeatherLocationStatus.granted
        : WeatherLocationStatus.whileInUseOnly;
    state = AsyncData(s);
    return s;
  }

  /// Abre la pantalla de Ajustes de la app (para permanentlyDenied / escalar).
  Future<void> openSettings() => openAppSettings();

  Future<WeatherLocationStatus> _check() async {
    if (!await Permission.location.serviceStatus.isEnabled) {
      return WeatherLocationStatus.serviceDisabled;
    }
    if (await Permission.locationAlways.isGranted) {
      return WeatherLocationStatus.granted;
    }
    final fg = await Permission.location.status;
    if (fg.isGranted) return WeatherLocationStatus.whileInUseOnly;
    if (fg.isPermanentlyDenied) return WeatherLocationStatus.permanentlyDenied;
    return WeatherLocationStatus.denied;
  }
}
