import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';

/// Dueño único del plugin de notificaciones locales.
///
/// `FlutterLocalNotificationsPlugin()` es un **singleton**, y su `initialize()`
/// define **un solo** callback de tap para toda la app: el segundo feature que
/// inicializa pisa el callback del primero. Por eso ni la inicialización ni el
/// ruteo pueden vivir adentro de cada feature — con dos features tocando el
/// mismo recurso global, ninguno puede arreglarlo sin pisar al otro.
///
/// Es la misma forma que `fcmBackgroundHandler` en `main.dart`: un callback
/// global único que rutea con un `switch` sobre un campo del payload.
///
/// Cada feature conserva su canal y su `show()`. Acá sube sólo quién
/// inicializa y a dónde lleva cada payload.

/// Payload con el que cada feature muestra su notificación local.
///
/// Viven acá y no en cada feature porque son el discriminador del ruteo, y el
/// ruteo es de este archivo.
const payloadNotificacionAcp = 'acp';
const payloadNotificacionDocumento = 'policy_document';

/// Ruta a la que lleva una notificación local, según el payload con el que se
/// mostró. `null` si el payload no es de ninguna conocida.
///
/// Función pura: es la única lógica del archivo y el único punto que se puede
/// testear sin el plugin de plataforma.
String? rutaDeNotificacion(String? payload) => switch (payload) {
      payloadNotificacionAcp => '/alertas',
      payloadNotificacionDocumento => '/inicio',
      _ => null,
    };

/// Inicializa el plugin **una sola vez** para toda la app, y resuelve el cold
/// start: si la app se abrió tocando una notificación, abre la pantalla de esa
/// notificación y sólo esa.
///
/// [conRuteo] es `false` en el isolate de background de FCM, donde hay que
/// poder mostrar notificaciones pero no hay navigator al cual llevar a nadie.
Future<void> initNotificacionesLocales({bool conRuteo = true}) async {
  final plugin = FlutterLocalNotificationsPlugin();

  // Silueta del isotipo, no el launcher: Android aplana el small icon por alpha, y el
  // launcher (isotipo sobre ink solido) se veria como un cuadrado blanco. Cada notifier
  // le pasa su propio `color`, con el que el sistema tinta la silueta.
  const android = AndroidInitializationSettings('@drawable/ic_stat_mango');
  const ios = DarwinInitializationSettings();

  await plugin.initialize(
    settings: const InitializationSettings(android: android, iOS: ios),
    onDidReceiveNotificationResponse: conRuteo
        ? (response) => irARutaDeNotificacion(response.payload)
        : null,
  );

  if (!conRuteo) {
    return;
  }

  // Cold start. La pregunta es del plugin, no de cada feature: responde por
  // todas las notificaciones locales y dice cuál se tocó, en
  // `notificationResponse`. Se hace una sola vez y se rutea por ese payload.
  final details = await plugin.getNotificationAppLaunchDetails();
  if (details?.didNotificationLaunchApp ?? false) {
    irARutaDeNotificacion(details?.notificationResponse?.payload);
  }
}

/// Navega a la ruta que corresponde a [payload], si corresponde a alguna.
/// Reintenta por frame hasta que el navigator raíz esté montado — en el cold
/// start todavía no hay árbol cuando esto se dispara.
void irARutaDeNotificacion(String? payload) {
  final ruta = rutaDeNotificacion(payload);
  if (ruta == null) {
    return;
  }

  void intentar() {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx != null) {
      ctx.go(ruta);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => intentar());
    }
  }

  intentar();
}
