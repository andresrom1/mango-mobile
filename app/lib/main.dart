import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/notifications/notificaciones_locales.dart';
import 'features/emergency/application/location_tracker.dart';
import 'features/home/application/policy_document_messaging.dart';
import 'features/weather/application/weather_messaging.dart';
import 'firebase_options.dart';

/// Handler **único** del isolate de background de FCM. DEBE ser top-level y
/// anotado con vm:entry-point para que el engine lo encuentre. FCM solo admite
/// un `onBackgroundMessage`, así que ruteamos por `type` a cada feature (el
/// push silencioso del clima y el de "documento nuevo" llegan por acá con la
/// app cerrada / en segundo plano).
@pragma('vm:entry-point')
Future<void> fcmBackgroundHandler(RemoteMessage message) async {
  // El isolate de background arranca limpio: hay que inicializar Firebase.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // También arranca sin el plugin de notificaciones locales inicializado, y sin
  // eso `show()` no muestra nada. Sin ruteo: acá no hay navigator al que ir.
  await initNotificacionesLocales(conRuteo: false);

  switch (message.data['type']) {
    case 'acp':
      await processAcpBackgroundData(message.data);
    case 'policy_document':
      await processPolicyDocumentData(message.data);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Necesito Ayuda (§4.3): puerto de comunicación con el isolate del foreground
  // service + opciones de la notificación persistente del tracking.
  FlutterForegroundTask.initCommunicationPort();
  LocationTracker.init();

  // El init real falla hasta que se corra `flutterfire configure` (firebase_options
  // todavía es placeholder). Lo atrapamos para que la app igual arranque en dev.
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

    // Handler único de background para todos los pushes data-only. Se registra
    // antes de los init de cada feature.
    FirebaseMessaging.onBackgroundMessage(fcmBackgroundHandler);

    // Dueño único del plugin de notificaciones locales: lo inicializa una sola
    // vez y rutea por payload tanto el tap como el cold start. Va antes que los
    // init de los features, que ya sólo registran su canal.
    await initNotificacionesLocales();

    // Feature 4.4 — suscribe al topic acp-ar y registra los handlers del push
    // silencioso. Depende de Firebase ya inicializado.
    await WeatherMessaging.init();

    // Documentación de póliza (doc v3 §3) — foreground listener + notificación
    // local. La suscripción al topic `account-{id}` la dispara el login.
    await PolicyDocumentMessaging.init();
  } catch (e) {
    debugPrint('⚠️  Firebase init falló: $e');
    debugPrint('    Corré `flutterfire configure` desde app/ para generar firebase_options.dart.');
  }

  runApp(const ProviderScope(child: MangoApp()));
}
