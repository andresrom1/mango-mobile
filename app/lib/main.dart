import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/emergency/application/location_tracker.dart';
import 'features/weather/application/weather_messaging.dart';
import 'firebase_options.dart';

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

    // Feature 4.4 — suscribe al topic acp-ar y registra los handlers del push
    // silencioso. Depende de Firebase ya inicializado.
    await WeatherMessaging.init();
  } catch (e) {
    debugPrint('⚠️  Firebase init falló: $e');
    debugPrint('    Corré `flutterfire configure` desde app/ para generar firebase_options.dart.');
  }

  runApp(const ProviderScope(child: MangoApp()));
}
