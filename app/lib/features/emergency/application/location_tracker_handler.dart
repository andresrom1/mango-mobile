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

/// Cuántas muestras se acumulan antes de subir un batch.
/// Con muestreo cada 10s → sube cada ~40s. El backend reproduce con offset, así
/// el mapa del contacto se mueve suave cada ~10s con un atraso ~constante.
const int _batchSize = 4;

/// Punto de entrada del isolate del foreground service.
///
/// DEBE ser una función top-level con `@pragma('vm:entry-point')` (igual que el
/// handler de FCM en Fase 4): el isolate la resuelve por nombre, no por closure.
@pragma('vm:entry-point')
void startLocationTrackerCallback() {
  FlutterForegroundTask.setTaskHandler(LocationTrackerHandler());
}

/// Muestrea la posición cada 10s y la sube en batches mientras el Estado 2 está
/// activo (spec v2 §4.3, mejora de cadencia).
///
/// Corre en su propio isolate, separado de la UI. Por eso sigue funcionando con
/// la pantalla apagada o la app en background (Android no mata un foreground
/// service con notificación persistente). Se autoriza con el `update_secret`
/// (decisión de seguridad C): no necesita el Sanctum token.
class LocationTrackerHandler extends TaskHandler {
  Dio? _dio;
  String? _token;
  String? _updateSecret;

  /// Buffer de muestras pendientes de subir: lat/lon + epoch ms del device.
  final List<Map<String, dynamic>> _buffer = [];

  /// Evita que dos lecturas de GPS se solapen si una tarda más que el tick.
  bool _sampling = false;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    final baseUrl = await FlutterForegroundTask.getData<String>(key: TrackerKeys.baseUrl);
    _token = await FlutterForegroundTask.getData<String>(key: TrackerKeys.token);
    _updateSecret =
        await FlutterForegroundTask.getData<String>(key: TrackerKeys.updateSecret);

    if (baseUrl != null) {
      _dio = Dio(BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        headers: {...EnvConfig.defaultHeaders},
      ));
    }

    // Primer fix apenas arranca y se sube solo (batch de 1) para que el contacto
    // vea el punto de partida sin esperar a completar el batch.
    await _tick(flushNow: true);
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    // Sube cuando junta el batch completo (~cada 40s con muestreo de 10s).
    _tick();
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    // Nada que limpiar: el isolate muere con el servicio.
  }

  /// Lee una muestra de GPS, la agrega al buffer y sube si corresponde.
  Future<void> _tick({bool flushNow = false}) async {
    if (_sampling) return;
    _sampling = true;
    try {
      final loc = await getDeviceLocation();
      if (loc != null) {
        _buffer.add({
          'lat': loc.lat,
          'lon': loc.lon,
          'sampled_at': DateTime.now().millisecondsSinceEpoch,
        });
      }
      if (_buffer.isNotEmpty && (flushNow || _buffer.length >= _batchSize)) {
        await _flush();
      }
    } finally {
      _sampling = false;
    }
  }

  /// Sube el buffer acumulado y lo limpia. Si la red falla, conserva el buffer
  /// para reintentar en el próximo tick (no se pierden muestras).
  Future<void> _flush() async {
    final dio = _dio;
    final token = _token;
    final secret = _updateSecret;
    if (dio == null || token == null || secret == null || _buffer.isEmpty) return;

    final batch = List<Map<String, dynamic>>.from(_buffer);
    try {
      await dio.patch<Map<String, dynamic>>(
        '/emergencia/tracking/$token/posicion',
        data: {'update_secret': secret, 'positions': batch},
      );
      _buffer.clear();
    } on DioException catch (e) {
      // 410: el tracking ya murió (revocado o venció a las 4hs). Frenamos el
      // servicio: no tiene sentido seguir muestreando.
      if (e.response?.statusCode == 410) {
        await FlutterForegroundTask.stopService();
        return;
      }
      // 404 / red / 429: conservamos el buffer y reintentamos en el próximo tick.
      debugPrint('Tracker PATCH falló: ${e.response?.statusCode ?? e.type}');
    } on Object catch (e) {
      debugPrint('Tracker PATCH error inesperado: $e');
    }
  }
}
