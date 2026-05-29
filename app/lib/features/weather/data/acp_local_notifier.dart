import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/acp_payload.dart';

/// Notificación local del aviso meteo, disparada solo cuando el device está
/// dentro del polígono (la decisión la toma AcpMessageProcessor).
///
/// El push de FCM es silencioso (data-only): el SO no muestra nada. Esta clase
/// es la que efectivamente le muestra algo al usuario, ya con el point-in-polygon
/// resuelto on-device.
class AcpLocalNotifier {
  AcpLocalNotifier(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static const _channelId = 'acp_alerts';
  static const _channelName = 'Alertas meteorológicas';
  static const _channelDesc =
      'Avisos a corto plazo del Servicio Meteorológico Nacional para tu zona.';

  /// Construye e inicializa el plugin. Idempotente: se puede llamar tanto en
  /// el arranque normal como al inicio del isolate de background.
  static Future<AcpLocalNotifier> create() async {
    final plugin = FlutterLocalNotificationsPlugin();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
    );

    // Canal Android (necesario en API 26+). Crear de nuevo es no-op.
    await plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: _channelDesc,
            importance: Importance.high,
          ),
        );

    return AcpLocalNotifier(plugin);
  }

  /// Muestra el aviso. El id de notificación deriva del cap:identifier para que
  /// una re-entrega del mismo aviso reemplace la notificación en vez de apilar.
  Future<void> show(AcpPayload acp) async {
    final body = acp.instruction.isNotEmpty ? acp.instruction : acp.areaDesc;

    await _plugin.show(
      id: acp.id.hashCode,
      title: acp.event,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
