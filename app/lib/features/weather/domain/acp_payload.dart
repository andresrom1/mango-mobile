import 'dart:convert';

/// Severidad del aviso CAP del SMN. El orden refleja gravedad creciente para
/// poder comparar (`index`) en el filtro de severidad del usuario.
enum AcpSeverity {
  minor,
  moderate,
  severe,
  extreme;

  /// Mapea el valor CAP (`Minor|Moderate|Severe|Extreme`). Cualquier otro valor
  /// cae en [AcpSeverity.minor] — es el más conservador para no spamear.
  static AcpSeverity fromWire(String value) {
    return switch (value) {
      'Minor' => AcpSeverity.minor,
      'Moderate' => AcpSeverity.moderate,
      'Severe' => AcpSeverity.severe,
      'Extreme' => AcpSeverity.extreme,
      _ => AcpSeverity.minor,
    };
  }

  /// Valor CAP original (capitalizado), para volver a serializar si hace falta.
  String toWire() => switch (this) {
        AcpSeverity.minor => 'Minor',
        AcpSeverity.moderate => 'Moderate',
        AcpSeverity.severe => 'Severe',
        AcpSeverity.extreme => 'Extreme',
      };
}

/// Tipo de mensaje CAP. El backend solo reenvía Alert/Update/Cancel.
enum AcpMsgType {
  alert,
  update,
  cancel;

  static AcpMsgType fromWire(String value) {
    return switch (value) {
      'Alert' => AcpMsgType.alert,
      'Update' => AcpMsgType.update,
      'Cancel' => AcpMsgType.cancel,
      _ => AcpMsgType.alert,
    };
  }

  String toWire() => switch (this) {
        AcpMsgType.alert => 'Alert',
        AcpMsgType.update => 'Update',
        AcpMsgType.cancel => 'Cancel',
      };
}

/// Aviso a Corto Plazo (ACP) del SMN, tal como llega en el push silencioso FCM.
///
/// Una sola clase por entidad (regla "no DTO"). El payload FCM es un mapa plano
/// de strings (limitación de los data messages), así que [fromFcmData] parsea
/// cada campo desde su string: `expires_at` es ISO-8601, `polygon` viene como
/// JSON `[[lat,lon],...]`.
///
/// El polígono define el área del aviso. La decisión de notificar al usuario
/// (point-in-polygon contra el GPS del device) se hace **on-device** — el
/// backend nunca conoce la ubicación del cliente. Spec v2 §4.4.
class AcpPayload {
  const AcpPayload({
    required this.id,
    required this.msgType,
    required this.event,
    required this.severity,
    required this.expiresAt,
    required this.areaDesc,
    required this.polygon,
    required this.instruction,
  });

  /// `cap:identifier` (urn:oid:...). Clave natural para dedup en el cliente.
  final String id;
  final AcpMsgType msgType;
  final String event;
  final AcpSeverity severity;
  final DateTime expiresAt;
  final String areaDesc;

  /// Vértices del polígono en formato `[lat, lon]`, cerrado (primer = último).
  final List<List<double>> polygon;
  final String instruction;

  /// True si el aviso ya venció contra [now] (default: ahora).
  bool isExpired([DateTime? now]) =>
      expiresAt.isBefore(now ?? DateTime.now());

  /// El SMN suele mandar `instruction` (y `description`) como `"---"` cuando no
  /// hay texto. Devuelve la instrucción real o `''` si es un placeholder vacío.
  /// No inventamos contenido: si el aviso no trae instrucción, no se muestra.
  String get instructionText {
    final t = instruction.trim();
    return RegExp(r'^[-\s]*$').hasMatch(t) ? '' : t;
  }

  /// True si hay una instrucción real para mostrar.
  bool get hasInstruction => instructionText.isNotEmpty;

  /// El `area_desc` del SMN viene como "PROVINCIA: DEPTO1 - DEPTO2.".
  /// Lo mostramos invertido, de lo más específico a lo más general:
  /// "DEPTO1 - DEPTO2, PROVINCIA". Si no tiene el separador ":", se devuelve
  /// tal cual (sin el punto final). No inventa datos: si el SMN no trae
  /// localidad, no se agrega.
  String get areaDescOrdered {
    final raw = areaDesc.trim().replaceAll(RegExp(r'\.\s*$'), '');
    if (raw.isEmpty) return raw;
    final idx = raw.indexOf(':');
    if (idx < 0) return raw;
    final provincia = raw.substring(0, idx).trim();
    final resto = raw.substring(idx + 1).trim();
    if (resto.isEmpty) return provincia;
    if (provincia.isEmpty) return resto;
    return '$resto, $provincia';
  }

  /// Construye desde el mapa de datos del push FCM (todos los values son strings).
  ///
  /// Lanza [FormatException] si falta un campo obligatorio o el polígono no es
  /// un JSON parseable — el handler de push lo atrapa y descarta el aviso.
  factory AcpPayload.fromFcmData(Map<String, dynamic> data) {
    final id = data['id'] as String?;
    final expiresRaw = data['expires_at'] as String?;
    final polygonRaw = data['polygon'] as String?;

    if (id == null || expiresRaw == null || polygonRaw == null) {
      throw const FormatException('Payload ACP incompleto: faltan campos obligatorios.');
    }

    return AcpPayload(
      id: id,
      msgType: AcpMsgType.fromWire((data['msg_type'] as String?) ?? 'Alert'),
      event: (data['event'] as String?) ?? '',
      severity: AcpSeverity.fromWire((data['severity'] as String?) ?? 'Minor'),
      expiresAt: DateTime.parse(expiresRaw),
      areaDesc: (data['area_desc'] as String?) ?? '',
      polygon: _parsePolygon(polygonRaw),
      instruction: (data['instruction'] as String?) ?? '',
    );
  }

  /// Serializa el aviso a un mapa JSON (para cachear el historial local).
  /// Misma forma que el payload FCM pero con `polygon` ya como lista anidada.
  Map<String, dynamic> toJson() => {
        'id': id,
        'msg_type': msgType.toWire(),
        'event': event,
        'severity': severity.toWire(),
        'expires_at': expiresAt.toIso8601String(),
        'area_desc': areaDesc,
        'polygon': polygon,
        'instruction': instruction,
      };

  /// Reconstruye desde el mapa producido por [toJson] (historial local).
  factory AcpPayload.fromJson(Map<String, dynamic> json) {
    final polygonRaw = json['polygon'];
    final points = <List<double>>[];
    if (polygonRaw is List) {
      for (final point in polygonRaw) {
        if (point is List && point.length == 2) {
          points.add([(point[0] as num).toDouble(), (point[1] as num).toDouble()]);
        }
      }
    }
    return AcpPayload(
      id: json['id'] as String,
      msgType: AcpMsgType.fromWire((json['msg_type'] as String?) ?? 'Alert'),
      event: (json['event'] as String?) ?? '',
      severity: AcpSeverity.fromWire((json['severity'] as String?) ?? 'Minor'),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      areaDesc: (json['area_desc'] as String?) ?? '',
      polygon: points,
      instruction: (json['instruction'] as String?) ?? '',
    );
  }

  static List<List<double>> _parsePolygon(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Polígono ACP no es una lista JSON.');
    }

    final points = <List<double>>[];
    for (final point in decoded) {
      if (point is List && point.length == 2) {
        final lat = (point[0] as num).toDouble();
        final lon = (point[1] as num).toDouble();
        points.add([lat, lon]);
      }
    }

    if (points.length < 3) {
      throw const FormatException('Polígono ACP con menos de 3 vértices.');
    }

    return points;
  }
}
