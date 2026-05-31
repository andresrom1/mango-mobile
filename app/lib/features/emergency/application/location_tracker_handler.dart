import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../../../core/config/env_config.dart';
import '../../weather/data/device_location.dart';

/// Claves con las que la UI le pasa los datos del tracking al isolate.
/// El isolate del foreground service arranca limpio (sin Riverpod ni el Dio
/// con el interceptor Sanctum), así que recibe todo por [FlutterForegroundTask.saveData].
abstract final class TrackerKeys {
  static const baseUrl = 'tracker.base_url';
  static const token = 'tracker.token';
  static const updateSecret = 'tracker.update_secret';
}

/// Punto de entrada del isolate del foreground service.
///
/// DEBE ser una función top-level con `@pragma('vm:entry-point')` (igual que el
/// handler de FCM en Fase 4): el isolate la resuelve por nombre, no por closure.
@pragma('vm:entry-point')
void startLocationTrackerCallback() {
  FlutterForegroundTask.setTaskHandler(LocationTrackerHandler());
}

/// Postea la posición del device cada ~2 min mientras el Estado 2 está activo.
///
/// Corre en su propio isolate, separado de la UI. Por eso sigue funcionando con
/// la pantalla apagada o la app en background (Android no mata un foreground
/// service con notificación persistente). Se autoriza con el `update_secret`
/// (decisión de seguridad C): no necesita el Sanctum token.
class LocationTrackerHandler extends TaskHandler {
  Dio? _dio;
  String? _baseUrl;
  String? _token;
  String? _updateSecret;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    _baseUrl = await FlutterForegroundTask.getData<String>(key: TrackerKeys.baseUrl);
    _token = await FlutterForegroundTask.getData<String>(key: TrackerKeys.token);
    _updateSecret =
        await FlutterForegroundTask.getData<String>(key: TrackerKeys.updateSecret);

    if (_baseUrl != null) {
      _dio = Dio(BaseOptions(
        baseUrl: _baseUrl!,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        headers: {...EnvConfig.defaultHeaders},
      ));
    }

    // Primer fix apenas arranca, sin esperar al primer tick de 2 min.
    await _postPosition();
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    _postPosition();
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    // Nada que limpiar: el isolate muere con el servicio.
  }

  Future<void> _postPosition() async {
    final dio = _dio;
    final token = _token;
    final secret = _updateSecret;
    if (dio == null || token == null || secret == null) return;

    // Reusa el lector de GPS one-shot (top-level, sin Riverpod). El permiso
    // "always" ya fue otorgado al activar el Estado 2.
    final loc = await getDeviceLocation();
    if (loc == null) return; // sin fix por ahora; reintenta en el próximo tick.

    try {
      await dio.patch<Map<String, dynamic>>(
        '/emergencia/tracking/$token/posicion',
        data: {
          'update_secret': secret,
          'lat': loc.lat,
          'lon': loc.lon,
        },
      );
    } on DioException catch (e) {
      // 410: el tracking ya murió (revocado en otro lado o venció a las 4hs).
      // Frenamos el servicio: no tiene sentido seguir posteando.
      if (e.response?.statusCode == 410) {
        await FlutterForegroundTask.stopService();
      }
      // 404 / red / 429: dejamos que reintente en el próximo tick.
      debugPrint('Tracker PATCH falló: ${e.response?.statusCode ?? e.type}');
    } on Object catch (e) {
      debugPrint('Tracker PATCH error inesperado: $e');
    }
  }
}
