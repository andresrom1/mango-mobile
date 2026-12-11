import 'dart:async';
import 'dart:math';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/notifications/notificaciones_locales.dart';

/// Se incrementa cada vez que llega un push de documento en **foreground**. La
/// Home lo escucha para refrescarse al instante (así aparece `tiene_documentos`
/// / el nuevo documento sin esperar al próximo resume). Mismo patrón que el
/// `acpProcessedNotifier` del feature de clima.
final policyDocReceivedTick = ValueNotifier<int>(0);

const _audienceKey = 'policy_documents.active_audience';
const _notificationId = 30201;

/// Los avisos usan un identificador aleatorio de la sesión local. Un push de
/// una cuenta anterior o de un cliente con el formato antiguo se descarta.
Future<bool> processPolicyDocumentData(
  Map<String, dynamic> data, {
  PolicyDocLocalNotifier? notifier,
}) async {
  if (data['type'] != 'policy_document') return false;

  final prefs = await SharedPreferences.getInstance();
  await prefs.reload();
  final audience = prefs.getString(_audienceKey);
  if (audience == null || data['audience'] != audience) return false;

  final notif = notifier ?? await PolicyDocLocalNotifier.create();
  await notif.show();
  policyDocReceivedTick.value++;
  return true;
}

class PolicyDocumentMessaging {
  StreamSubscription<String>? _rotation;
  Future<void> _pending = Future.value();
  int _generation = 0;

  /// Reutiliza la asociación al restaurar la sesión y la actualiza al rotar el token.
  void register(Future<void> Function(String audience, String token) send) {
    final messaging = FirebaseMessaging.instance;
    final generation = _generation;
    void sync(String? token) {
      _enqueue(() async {
        if (generation != _generation || token == null) return;
        final prefs = await SharedPreferences.getInstance();
        final random = Random.secure();
        final audience =
            prefs.getString(_audienceKey) ??
            List.generate(
              32,
              (_) => random.nextInt(16).toRadixString(16),
            ).join();
        if (!await prefs.setString(_audienceKey, audience) ||
            generation != _generation) {
          return;
        }
        await send(audience, token);
      });
    }

    _rotation ??= messaging.onTokenRefresh.listen(sync, onError: (Object _) {});
    unawaited(messaging.getToken().then(sync).catchError((Object _) {}));
  }

  Future<void> clear({
    Future<void> Function(String audience)? unregister,
  }) async {
    _generation++;
    await _rotation?.cancel();
    _rotation = null;
    await _enqueue(() async {
      final prefs = await SharedPreferences.getInstance();
      final audience = prefs.getString(_audienceKey);
      await prefs.remove(_audienceKey);
      try {
        await FlutterLocalNotificationsPlugin().cancel(id: _notificationId);
      } finally {
        if (audience != null && unregister != null) await unregister(audience);
      }
    });
  }

  Future<void> _enqueue(Future<void> Function() operation) {
    _pending = _pending.then((_) => operation()).catchError((Object _) {});
    return _pending;
  }

  static Future<void> init() async {
    // El canal Android del feature. El tap y el cold start los rutea
    // `initNotificacionesLocales()`, que ya corrió en `main()`.
    final notifier = await PolicyDocLocalNotifier.create();

    // Foreground: el SO no despierta el background handler; procesamos acá.
    FirebaseMessaging.onMessage.listen((message) {
      processPolicyDocumentData(message.data, notifier: notifier);
    });
  }
}

/// Notificación local del push "documento nuevo". El push de FCM es data-only
/// (silencioso): esta clase es la que efectivamente le muestra algo al usuario.
class PolicyDocLocalNotifier {
  PolicyDocLocalNotifier(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static const _channelId = 'policy_documents';
  static const _channelName = 'Documentos de póliza';
  static const _channelDesc =
      'Avisos cuando tu Productor carga un documento nuevo en tu póliza.';

  /// Registra el canal Android y devuelve el notificador. Idempotente: sirve
  /// tanto en el arranque normal como en el isolate de background.
  ///
  /// **No inicializa el plugin.** Eso lo hace `initNotificacionesLocales()`,
  /// una sola vez para toda la app.
  static Future<PolicyDocLocalNotifier> create() async {
    final plugin = FlutterLocalNotificationsPlugin();

    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: _channelDesc,
            importance: Importance.high,
          ),
        );

    return PolicyDocLocalNotifier(plugin);
  }

  Future<void> show() async {
    const title = 'Tenés un documento nuevo';
    const body = 'Abrí Mango para consultar tus documentos.';

    await _plugin.show(
      id: _notificationId,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFFFF6B00),
          visibility: NotificationVisibility.private,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: payloadNotificacionDocumento,
    );
  }
}
