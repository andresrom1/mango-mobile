import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../../../core/config/env_config.dart';
import '../domain/emergency_tracking.dart';
import 'location_tracker_handler.dart';

/// Control del foreground service que comparte la ubicación (Estado 2).
///
/// Spec v2 §4.3: el tracking actualiza la posición cada 2 min hasta 4hs, incluso
/// con la app en background o la pantalla apagada. En Android eso exige un
/// foreground service con notificación persistente ("MANGO está compartiendo tu
/// ubicación con tus contactos"); en iOS, background location modes.
abstract final class LocationTracker {
  /// Intervalo de muestreo del GPS. El device junta varias muestras y las sube
  /// en batch (~cada 40s); el backend las reproduce con offset para que el mapa
  /// del contacto se mueva suave cada ~10s (mejora de cadencia §4.3).
  static const Duration sampleInterval = Duration(seconds: 10);

  static const String _channelId = 'mango_location_sharing';

  /// Meta-data del manifest que apunta a `@drawable/ic_stat_mango`. El plugin resuelve el
  /// icono por este nombre; sin esto la notificación persistente hereda el launcher, que
  /// como silueta es un cuadrado blanco.
  static const String _notificationIconMetaData =
      'ar.com.mangobroker.mango_mobile.service.NOTIFICATION_ICON';

  /// Configura el plugin. Idempotente — se puede llamar en cada arranque de app.
  static void init() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: _channelId,
        channelName: 'Compartir ubicación',
        channelDescription:
            'Activo mientras compartís tu ubicación en una emergencia.',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(
          sampleInterval.inMilliseconds,
        ),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  /// Arranca el servicio para [tracking]. Devuelve true si quedó corriendo.
  ///
  /// Le pasa al isolate el secreto de escritura + token + base URL vía
  /// [FlutterForegroundTask.saveData] (el isolate no tiene acceso a Riverpod).
  static Future<bool> start(EmergencyTracking tracking) async {
    await FlutterForegroundTask.saveData(
      key: TrackerKeys.baseUrl,
      value: EnvConfig.mobileApiUrl,
    );
    await FlutterForegroundTask.saveData(
      key: TrackerKeys.updateSecret,
      value: tracking.updateSecret,
    );
    await FlutterForegroundTask.saveData(
      key: TrackerKeys.expiresAt,
      value: tracking.expiresAt.millisecondsSinceEpoch,
    );
    if (!await FlutterForegroundTask.saveData(
      key: TrackerKeys.token,
      value: tracking.token,
    )) {
      return false;
    }

    if (await FlutterForegroundTask.isRunningService) {
      final result = await FlutterForegroundTask.restartService();
      return result is ServiceRequestSuccess;
    }

    final result = await FlutterForegroundTask.startService(
      serviceId: 911,
      serviceTypes: [ForegroundServiceTypes.location],
      notificationTitle: 'MANGO está compartiendo tu ubicación',
      notificationText: 'Tus contactos pueden ver dónde estás.',
      notificationIcon: const NotificationIcon(
        metaDataName: _notificationIconMetaData,
      ),
      callback: startLocationTrackerCallback,
    );
    return result is ServiceRequestSuccess;
  }

  /// Frena el servicio (Estado 4 o al expirar). Limpia los datos del isolate.
  static Future<void> stop() async {
    await FlutterForegroundTask.removeData(key: TrackerKeys.token);
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
    await FlutterForegroundTask.removeData(key: TrackerKeys.updateSecret);
    await FlutterForegroundTask.removeData(key: TrackerKeys.baseUrl);
    await FlutterForegroundTask.removeData(key: TrackerKeys.expiresAt);
  }

  static Future<bool> get isRunning => FlutterForegroundTask.isRunningService;
}
