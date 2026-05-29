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
    required this.cuotaDue,
    required this.vigencia,
    required this.estado,
    required this.metadata,
  });

  final int id;
  final int riskId;
  final String label;
  final String patente;
  final String numero;
  final String company;
  final String coverage;
  final String coverageDetail;
  final num sumAsegurada;
  final num cuota;
  final DateTime? cuotaDue;
  final DateTime vigencia;
  final PolizaEstado estado;
  final VehicleMetadata metadata;

  factory Poliza.fromJson(Map<String, dynamic> json) {
    return Poliza(
      id: json['id'] as int,
      riskId: json['risk_id'] as int,
      label: json['label'] as String,
      patente: json['patente'] as String,
      numero: json['numero'] as String,
      company: json['company'] as String,
      coverage: json['coverage'] as String,
      coverageDetail: json['coverage_detail'] as String,
      sumAsegurada: _parseNum(json['sum_asegurada']),
      cuota: _parseNum(json['cuota']),
      cuotaDue: _parseDate(json['cuota_due'] as String?),
      vigencia: _parseDate(json['vigencia'] as String)!,
      estado: PolizaEstado.fromWire(json['estado'] as String),
      metadata: VehicleMetadata.fromJson(
        json['metadata'] as Map<String, dynamic>,
      ),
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
        'cuota': cuota.toString(),
        'cuota_due': cuotaDue?.toIso8601String().substring(0, 10),
        'vigencia': vigencia.toIso8601String().substring(0, 10),
        'estado': estado.toWire(),
        'metadata': metadata.toJson(),
      };
}

num _parseNum(Object? value) {
  if (value is num) return value;
  if (value is String) return num.parse(value);
  throw FormatException('Valor numérico inválido: $value');
}

DateTime? _parseDate(String? value) {
  if (value == null) return null;
  return DateTime.parse(value);
}
