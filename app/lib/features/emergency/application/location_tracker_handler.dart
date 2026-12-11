import 'package:dio/dio.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:geolocator/geolocator.dart'
    show Geolocator, LocationAccuracy, LocationAccuracyStatus;

import '../../../core/config/env_config.dart';
import '../../weather/data/device_location.dart';

/// Claves con las que la UI le pasa los datos del tracking al isolate.
/// El isolate del foreground service arranca limpio (sin Riverpod ni el Dio
/// con el interceptor Sanctum), así que recibe todo por [FlutterForegroundTask.saveData].
abstract final class TrackerKeys {
  static const baseUrl = 'tracker.base_url';
  static const token = 'tracker.token';
  static const updateSecret = 'tracker.update_secret';
  static const expiresAt = 'tracker.expires_at';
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
  int? _expiresAt;
  bool _stopped = false;
  final _cancelRequest = CancelToken();

  /// Buffer de muestras pendientes de subir: lat/lon + epoch ms del device.
  final List<Map<String, dynamic>> _buffer = [];

  /// Evita que dos lecturas de GPS se solapen si una tarda más que el tick.
  bool _sampling = false;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    final baseUrl = await FlutterForegroundTask.getData<String>(
      key: TrackerKeys.baseUrl,
    );
    _token = await FlutterForegroundTask.getData<String>(
      key: TrackerKeys.token,
    );
    _updateSecret = await FlutterForegroundTask.getData<String>(
      key: TrackerKeys.updateSecret,
    );
    _expiresAt = await FlutterForegroundTask.getData<int>(
      key: TrackerKeys.expiresAt,
    );

    if (baseUrl != null) {
      _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          headers: {...EnvConfig.defaultHeaders},
        ),
      );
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
    _stopped = true;
    _cancelRequest.cancel();
    _buffer.clear();
    _dio?.close(force: true);
  }

  /// Lee una muestra de GPS, la agrega al buffer y sube si corresponde.
  Future<void> _tick({bool flushNow = false}) async {
    if (_sampling || _stopped) return;
    _sampling = true;
    try {
      final token = _token;
      if (token == null ||
          token !=
              await FlutterForegroundTask.getData<String>(
                key: TrackerKeys.token,
              )) {
        _stopped = true;
        _buffer.clear();
        return;
      }
      final expiresAt = _expiresAt;
      if (_updateSecret == null ||
          expiresAt == null ||
          DateTime.now().millisecondsSinceEpoch >= expiresAt ||
          await Geolocator.getLocationAccuracy() !=
              LocationAccuracyStatus.precise) {
        await _endTracking();
        return;
      }
      final loc = await getDeviceLocation(accuracy: LocationAccuracy.high);
      if (_stopped) return;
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

  Future<void> _endTracking() async {
    _stopped = true;
    await FlutterForegroundTask.removeData(key: TrackerKeys.baseUrl);
    await FlutterForegroundTask.removeData(key: TrackerKeys.token);
    await FlutterForegroundTask.removeData(key: TrackerKeys.updateSecret);
    await FlutterForegroundTask.removeData(key: TrackerKeys.expiresAt);
    await FlutterForegroundTask.stopService();
  }

  /// Sube el buffer acumulado y lo limpia. Si la red falla, conserva el buffer
  /// para reintentar en el próximo tick (no se pierden muestras).
  Future<void> _flush() async {
    final dio = _dio;
    final token = _token;
    final secret = _updateSecret;
    if (dio == null || token == null || secret == null || _buffer.isEmpty) {
      return;
    }
    if (_stopped ||
        token !=
            await FlutterForegroundTask.getData<String>(
              key: TrackerKeys.token,
            )) {
      return;
    }

    final batch = List<Map<String, dynamic>>.from(_buffer);
    try {
      await dio.patch<Map<String, dynamic>>(
        '/emergencia/tracking/$token/posicion',
        data: {'update_secret': secret, 'positions': batch},
        cancelToken: _cancelRequest,
      );
      _buffer.clear();
    } on DioException catch (e) {
      // 410: el tracking ya murió (revocado o venció a las 4hs). Frenamos el
      // servicio: no tiene sentido seguir muestreando.
      if (e.response?.statusCode == 404 || e.response?.statusCode == 410) {
        await _endTracking();
        return;
      }
      // Error de red / 429: conservar el buffer para el próximo tick.
    }
  }
}
