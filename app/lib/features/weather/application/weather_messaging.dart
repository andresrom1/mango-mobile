import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../firebase_options.dart';
import '../data/acp_dedup_store.dart';
import '../data/acp_history_store.dart';
import '../data/acp_local_notifier.dart';
import '../data/device_location.dart';
import '../data/weather_prefs_store.dart';
import 'acp_message_processor.dart';

/// Topic FCM al que el backend hace fan-out de los avisos del SMN.
const _topic = 'acp-ar';

/// Construye el pipeline con implementaciones reales y procesa el data message.
///
/// Se usa tanto en foreground como en el isolate de background, por eso arma
/// sus dependencias desde cero (sin Riverpod): SharedPreferences, geolocator y
/// flutter_local_notifications funcionan en ambos contextos.
Future<AcpResult?> _handleAcpData(Map<String, dynamic> data) async {
  // Solo nos interesan los pushes de tipo "acp"; ignoramos cualquier otro.
  if (data['type'] != 'acp') return null;

  final notifier = await AcpLocalNotifier.create();
  final processor = AcpMessageProcessor(
    dedup: await AcpDedupStore.open(),
    prefs: await WeatherPrefsStore.open(),
    getLocation: getDeviceLocation,
    showNotification: notifier.show,
    history: await AcpHistoryStore.open(),
  );

  final result = await processor.process(data);
  debugPrint('🌦️  ACP procesado: $result (${data['id']})');
  return result;
}

/// Handler del isolate de background de FCM. DEBE ser top-level y anotado con
/// vm:entry-point para que el engine lo encuentre. Corre con la app cerrada o
/// en segundo plano — ahí es donde Android entrega el push silencioso.
@pragma('vm:entry-point')
Future<void> weatherBackgroundHandler(RemoteMessage message) async {
  // El isolate de background arranca limpio: hay que inicializar Firebase.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await _handleAcpData(message.data);
}

/// Inicialización del feature 4.4 del lado del cliente. Se llama una vez al
/// arrancar la app, después de `Firebase.initializeApp`.
class WeatherMessaging {
  const WeatherMessaging._();

  static Future<void> init() async {
    final messaging = FirebaseMessaging.instance;

    // Pide permiso de notificaciones (Android 13+ / iOS). Sin esto el aviso
    // local no se muestra aunque el point-in-polygon dé dentro.
    await messaging.requestPermission();

    // Fan-out por topic: el backend nunca conoce a este device.
    await messaging.subscribeToTopic(_topic);

    // Background / app cerrada.
    FirebaseMessaging.onBackgroundMessage(weatherBackgroundHandler);

    // App en foreground: el SO no despierta el background handler, lo
    // procesamos acá mismo.
    FirebaseMessaging.onMessage.listen((message) {
      _handleAcpData(message.data);
    });
  }
}
