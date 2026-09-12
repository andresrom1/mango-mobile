import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../core/notifications/notificaciones_locales.dart';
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

  /// Registra el canal Android y devuelve el notificador. Idempotente: se
  /// puede llamar tanto en el arranque normal como en el isolate de background.
  ///
  /// **No inicializa el plugin.** Eso lo hace `initNotificacionesLocales()`,
  /// una sola vez para toda la app: el plugin es un singleton y su
  /// `initialize()` define un único callback de tap, así que dos features
  /// inicializándolo por su cuenta se pisan entre sí.
  static Future<AcpLocalNotifier> create() async {
    final plugin = FlutterLocalNotificationsPlugin();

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
      payload: payloadNotificacionAcp,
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
