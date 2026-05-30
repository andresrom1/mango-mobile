import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/acp_payload.dart';

/// Payload que viaja en la notificación local para identificarla al tocarla.
const acpNotificationPayload = 'acp';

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
  ///
  /// [onTap] se invoca cuando el usuario toca la notificación (solo aplica en
  /// el isolate principal; en background el tap relanza la app).
  static Future<AcpLocalNotifier> create({
    void Function(String? payload)? onTap,
  }) async {
    final plugin = FlutterLocalNotificationsPlugin();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: onTap == null
          ? null
          : (response) => onTap(response.payload),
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

  /// True si la app se abrió tocando una de estas notificaciones (cold start).
  Future<bool> launchedFromNotification() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp ?? false;
  }

  /// Muestra el aviso. El id de notificación deriva del cap:identifier para que
  /// una re-entrega del mismo aviso reemplace la notificación en vez de apilar.
  Future<void> show(AcpPayload acp) async {
    final zona = acp.areaDescOrdered;
    // El SMN suele no traer instrucción ("---"); en ese caso el cuerpo es la zona.
    final cuerpo = acp.hasInstruction ? acp.instructionText : zona;

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.event,
      color: _color(acp.severity),
      colorized: false,
      ticker: acp.event,
      subText: zona.isNotEmpty ? zona : null,
      styleInformation: BigTextStyleInformation(
        cuerpo,
        contentTitle: acp.event,
        summaryText: zona.isNotEmpty ? zona : null,
      ),
    );

    await _plugin.show(
      id: acp.id.hashCode,
      title: acp.event,
      body: cuerpo,
      notificationDetails: NotificationDetails(
        android: androidDetails,
        iOS: const DarwinNotificationDetails(
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
      ),
      payload: acpNotificationPayload,
    );
  }

  /// Color de acento de la notificación según la severidad (tokens MANGO).
  Color _color(AcpSeverity severity) => switch (severity) {
        AcpSeverity.extreme => const Color(0xFFF26B6B), // bad
        AcpSeverity.severe => const Color(0xFFFF6B00), // mango
        AcpSeverity.moderate => const Color(0xFFF0B82F), // warn
        AcpSeverity.minor => const Color(0xFFA0978A), // paperDim
      };
}
