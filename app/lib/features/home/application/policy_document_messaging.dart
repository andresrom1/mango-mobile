import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../core/notifications/notificaciones_locales.dart';
import '../domain/policy_document.dart';

/// Prefijo del topic FCM por cuenta. El nombre real es `account-{user.id}`
/// (doc v3 §3). El backend publica acá el push "documento nuevo".
const _accountTopicPrefix = 'account-';

/// Se incrementa cada vez que llega un push de documento en **foreground**. La
/// Home lo escucha para refrescarse al instante (así aparece `tiene_documentos`
/// / el nuevo documento sin esperar al próximo resume). Mismo patrón que el
/// `acpProcessedNotifier` del feature de clima.
final policyDocReceivedTick = ValueNotifier<int>(0);

/// Suscribe el dispositivo al topic de la cuenta. Idempotente (FCM no apila).
Future<void> subscribeToAccountTopic(int userId) =>
    FirebaseMessaging.instance.subscribeToTopic('$_accountTopicPrefix$userId');

/// Desuscribe al cerrar sesión, para no seguir recibiendo pushes de esa cuenta.
Future<void> unsubscribeFromAccountTopic(int userId) =>
    FirebaseMessaging.instance.unsubscribeFromTopic('$_accountTopicPrefix$userId');

/// Procesa el data message "documento nuevo". Filtra por `type`; ignora
/// cualquier otro. Es data-only: no trae el PDF, solo avisa. La descarga real
/// va por `GET /polizas/{id}/documentos` cuando el usuario abre la card.
///
/// Se usa en foreground (con [notifier] ya inicializado) y en el isolate de
/// background (arma su propio notifier).
Future<bool> processPolicyDocumentData(
  Map<String, dynamic> data, {
  PolicyDocLocalNotifier? notifier,
}) async {
  if (data['type'] != 'policy_document') return false;

  final notif = notifier ?? await PolicyDocLocalNotifier.create();
  final kind = PolicyDocumentKind.fromWire((data['kind'] as String?) ?? 'otro');
  await notif.show(
    polizaId: (data['poliza_id'] as String?) ?? '',
    kind: kind,
  );

  debugPrint('📄 Documento nuevo (póliza ${data['poliza_id']}, ${kind.wire})');
  policyDocReceivedTick.value++;
  return true;
}

/// Inicialización del feature del lado del cliente. Se llama una vez al
/// arrancar, después de `Firebase.initializeApp`. La suscripción al topic la
/// dispara el login (no acá: depende del `user.id`).
class PolicyDocumentMessaging {
  const PolicyDocumentMessaging._();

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
            AndroidFlutterLocalNotificationsPlugin>()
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

  /// Muestra el aviso. El id deriva de póliza + kind para que una re-entrega
  /// del mismo documento reemplace la notificación en vez de apilarla.
  Future<void> show({
    required String polizaId,
    required PolicyDocumentKind kind,
  }) async {
    const title = 'Tenés un documento nuevo';
    final body = 'Se cargó ${_articled(kind)} en tu póliza.';

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      color: const Color(0xFFFF6B00), // mango
      styleInformation: BigTextStyleInformation(body, contentTitle: title),
    );

    await _plugin.show(
      id: '$polizaId:${kind.wire}'.hashCode,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: androidDetails,
        iOS: const DarwinNotificationDetails(),
      ),
      payload: payloadNotificacionDocumento,
    );
  }

  /// "un endoso", "una póliza"… para que el cuerpo lea natural. Default al label.
  String _articled(PolicyDocumentKind kind) => switch (kind) {
        PolicyDocumentKind.poliza => 'una nueva póliza',
        PolicyDocumentKind.certificado => 'un nuevo certificado de cobertura',
        PolicyDocumentKind.endoso => 'un nuevo endoso',
        PolicyDocumentKind.cupon => 'un nuevo cupón de pago',
        PolicyDocumentKind.circulationCard => 'una nueva cédula de circulación',
        PolicyDocumentKind.certificadoMercosur => 'un nuevo certificado Mercosur',
        PolicyDocumentKind.otro => 'un documento nuevo',
      };
}
