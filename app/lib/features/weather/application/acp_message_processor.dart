import '../data/acp_dedup_store.dart';
import '../data/acp_history_store.dart';
import '../data/weather_prefs_store.dart';
import '../domain/acp_payload.dart';
import '../domain/point_in_polygon.dart';

/// Coordenada del device, en `[lat, lon]`. El GPS nunca sale del teléfono.
typedef DeviceLocation = ({double lat, double lon});

/// Obtiene la ubicación actual del device, o null si no hay permiso / falla.
typedef LocationGetter = Future<DeviceLocation?> Function();

/// Dispara la notificación local del aviso.
typedef NotificationShower = Future<void> Function(AcpPayload acp);

/// Resultado del procesamiento de un push ACP — útil para logging/tests.
enum AcpResult {
  /// Notificación local disparada (device dentro del polígono).
  notified,

  /// Payload malformado o incompleto.
  malformed,

  /// Aviso ya vencido al llegar.
  expired,

  /// La severidad está apagada en las preferencias del usuario.
  severityOff,

  /// Ya se notificó este aviso antes (dedup).
  duplicate,

  /// No se pudo obtener la ubicación (sin permiso / timeout). Se reintenta
  /// en la próxima entrega del mismo aviso.
  noLocation,

  /// El device está fuera del polígono del aviso.
  outside,
}

/// Pipeline on-device del feature 4.4: decide si un push ACP debe disparar
/// notificación local, **sin que el GPS salga del teléfono**.
///
/// Orden de las comprobaciones (importante por el dedup):
///   1. parsear el payload (malformado → descartar)
///   2. ¿vencido? → descartar
///   3. ¿severidad habilitada por el usuario? → si no, descartar
///   4. ¿ya notificado (dedup)? → descartar
///   5. leer GPS → si no hay, descartar SIN marcar dedup (permite reintento)
///   6. point-in-polygon → si está afuera, descartar SIN marcar dedup
///      (el device puede moverse adentro en una entrega posterior)
///   7. adentro → marcar dedup + disparar notificación
///
/// Marcar el dedup recién en el paso 7 garantiza que un fallo transitorio de
/// GPS o un device momentáneamente afuera no supriman el aviso para siempre.
class AcpMessageProcessor {
  AcpMessageProcessor({
    required this.dedup,
    required this.prefs,
    required this.getLocation,
    required this.showNotification,
    this.history,
  });

  final AcpDedupStore dedup;
  final WeatherPrefsStore prefs;
  final LocationGetter getLocation;
  final NotificationShower showNotification;

  /// Historial local de avisos disparados (para la pestaña Alertas). Opcional
  /// para facilitar los tests del pipeline.
  final AcpHistoryStore? history;

  Future<AcpResult> process(Map<String, dynamic> data, {DateTime? now}) async {
    now ??= DateTime.now();

    final AcpPayload acp;
    try {
      acp = AcpPayload.fromFcmData(data);
    } on FormatException {
      return AcpResult.malformed;
    }

    if (acp.isExpired(now)) {
      return AcpResult.expired;
    }

    if (!prefs.isEnabled(acp.severity)) {
      return AcpResult.severityOff;
    }

    if (dedup.hasSeen(acp.id, now: now)) {
      return AcpResult.duplicate;
    }

    final location = await getLocation();
    if (location == null) {
      return AcpResult.noLocation;
    }

    if (!pointInPolygon(location.lat, location.lon, acp.polygon)) {
      return AcpResult.outside;
    }

    dedup.markSeen(acp.id, acp.expiresAt, now: now);
    await showNotification(acp);
    await history?.add(acp, firedAt: now);
    return AcpResult.notified;
  }
}
