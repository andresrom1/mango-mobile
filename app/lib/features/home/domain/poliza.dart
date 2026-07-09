import 'vehicle_metadata.dart';

/// Estado de la póliza tal como lo expone el backend (`polizas.estado`).
enum PolizaEstado {
  vigente,
  emitida,
  vencida;

  static PolizaEstado fromWire(String value) {
    return switch (value) {
      'vigente' => PolizaEstado.vigente,
      'emitida' => PolizaEstado.emitida,
      'vencida' => PolizaEstado.vencida,
      _ => throw FormatException('Estado de póliza desconocido: $value'),
    };
  }

  String toWire() => name;
}

/// Póliza propia del cliente. Una sola clase por entidad (regla "no DTO" —
/// ver `~/.claude/memory/principle_no_dto.md`).
///
/// El backend stringifica `sum_asegurada` y `cuota` porque vienen como
/// `decimal(15,2)` desde PostgreSQL: los parseamos a [num] al entrar.
class Poliza {
  const Poliza({
    required this.id,
    required this.riskId,
    required this.label,
    required this.patente,
    required this.numero,
    required this.company,
    required this.coverage,
    required this.coverageDetail,
    required this.sumAsegurada,
    required this.cuota,
    required this.estado,
    required this.metadata,
    this.tieneDocumentos = false,
  });

  final int id;
  final int riskId;
  final String label;

  /// Nullables porque el backend los define nullable (ver migración
  /// `create_polizas_table`) o los deriva de `risk.metadata`, que en datos
  /// reales ingeridos puede no tenerlos. Regla "cero datos inventados": si el
  /// backend no lo manda, la UI no lo muestra (no rellena).
  final String? patente;
  final String? numero;
  final String company;
  final String coverage;
  final String? coverageDetail;
  final num sumAsegurada;
  final num? cuota;
  final PolizaEstado estado;
  final VehicleMetadata metadata;

  /// Si el backend tiene documentos (PDFs) cargados para esta póliza vigente
  /// (doc v3 §1.2, campo aditivo `tiene_documentos`). Solo si es true se ofrece
  /// la descarga en la card. Default false: una póliza de cache vieja (sin el
  /// campo) simplemente no muestra la acción hasta el próximo refresh.
  final bool tieneDocumentos;

  factory Poliza.fromJson(Map<String, dynamic> json) {
    return Poliza(
      id: json['id'] as int,
      riskId: json['risk_id'] as int,
      label: json['label'] as String,
      patente: json['patente'] as String?,
      numero: json['numero'] as String?,
      company: json['company'] as String,
      coverage: json['coverage'] as String,
      coverageDetail: json['coverage_detail'] as String?,
      sumAsegurada: _parseNum(json['sum_asegurada']),
      cuota: _parseOptionalNum(json['cuota']),
      estado: PolizaEstado.fromWire(json['estado'] as String),
      metadata: VehicleMetadata.fromJson(
        json['metadata'] as Map<String, dynamic>,
      ),
      tieneDocumentos: (json['tiene_documentos'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'risk_id': riskId,
        'label': label,
        'patente': patente,
        'numero': numero,
        'company': company,
        'coverage': coverage,
        'coverage_detail': coverageDetail,
        'sum_asegurada': sumAsegurada.toString(),
        'cuota': cuota?.toString(),
        'estado': estado.toWire(),
        'metadata': metadata.toJson(),
        'tiene_documentos': tieneDocumentos,
      };
}

num _parseNum(Object? value) {
  if (value is num) return value;
  if (value is String) return num.parse(value);
  throw FormatException('Valor numérico inválido: $value');
}

/// Igual que [_parseNum] pero tolera `null` — el backend define `cuota` como
/// columna nullable (`decimal(...)->nullable()`).
num? _parseOptionalNum(Object? value) {
  if (value == null) return null;
  return _parseNum(value);
}
