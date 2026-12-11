import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../data/acp_dedup_store.dart';
import '../data/acp_history_store.dart';
import '../data/acp_local_notifier.dart';
import '../data/device_location.dart';
import '../data/weather_prefs_store.dart';
import 'acp_message_processor.dart';
import 'weather_permission_controller.dart';

/// Topic FCM al que el backend hace fan-out de los avisos del SMN.
const _topic = 'acp-ar';

/// Se incrementa cada vez que un aviso dispara notificación en **foreground**.
/// La pestaña Alertas lo escucha para refrescar el historial al instante (sin
/// esperar a un resume de la app). En el isolate de background no tiene oyentes
/// — el historial igual queda en disco y se lee al volver a foco.
final acpProcessedNotifier = ValueNotifier<int>(0);

/// Construye el pipeline con implementaciones reales y procesa el data message.
///
/// Se usa tanto en foreground como en el isolate de background, por eso arma
/// sus dependencias desde cero (sin Riverpod): SharedPreferences, geolocator y
/// flutter_local_notifications funcionan en ambos contextos. En foreground se
/// reutiliza el [notifier] que ya armó `init()`, para no volver a registrar el
/// canal en cada mensaje.
Future<AcpResult?> _handleAcpData(
  Map<String, dynamic> data, {
  AcpLocalNotifier? notifier,
}) async {
  // Solo nos interesan los pushes de tipo "acp"; ignoramos cualquier otro.
  if (data['type'] != 'acp') return null;

  final prefs = await WeatherPrefsStore.open();
  await prefs.reload();
  if (!prefs.hasLocationConsent) return null;

  final notif = notifier ?? await AcpLocalNotifier.create();
  final processor = AcpMessageProcessor(
    dedup: await AcpDedupStore.open(),
    prefs: prefs,
    getLocation: () async {
      final status = await checkWeatherLocation(prefs);
      return status.isUsable ? getDeviceLocation() : null;
    },
    showNotification: notif.show,
    history: await AcpHistoryStore.open(),
  );

  final result = await processor.process(data);

  // Avisar a la UI (si está viva en este isolate) para refrescar el historial.
  if (result == AcpResult.notified) {
    acpProcessedNotifier.value++;
  }
  return result;
}

/// Procesa un data message de tipo "acp" desde el isolate de background. Lo
/// invoca el handler unificado de FCM (`main.dart`), que rutea por `type`.
/// Firebase ya quedó inicializado por ese handler.
Future<void> processAcpBackgroundData(Map<String, dynamic> data) =>
    _handleAcpData(data);

/// Inicialización del feature 4.4 del lado del cliente. Se llama una vez al
/// arrancar la app, después de `Firebase.initializeApp`.
class WeatherMessaging {
  const WeatherMessaging._();

  static Future<void> init() async {
    final messaging = FirebaseMessaging.instance;

    // Pide permiso de notificaciones (Android 13+ / iOS). Sin esto el aviso
    // local no se muestra aunque el point-in-polygon dé dentro.
    await messaging.requestPermission();

    // El canal Android del feature. El tap y el cold start los rutea
    // `initNotificacionesLocales()`, que ya corrió en `main()`.
    final notifier = await AcpLocalNotifier.create();

    // Refuerzo explícito de POST_NOTIFICATIONS vía el plugin local (la
    // notificación que mostramos es local, no del notification message de FCM).
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    // Fan-out por topic: el backend nunca conoce a este device.
    await messaging.subscribeToTopic(_topic);

    // El handler de background (app cerrada / segundo plano) es **único** para
    // toda la app y se registra en `main.dart` (rutea por `type`).

    // App en foreground: el SO no despierta el background handler, lo
    // procesamos acá mismo, reutilizando el notifier ya armado.
    FirebaseMessaging.onMessage.listen((message) {
      _handleAcpData(message.data, notifier: notifier);
    });
  }
}
