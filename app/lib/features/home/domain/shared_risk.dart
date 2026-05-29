/// Riesgo compartido — participación del usuario como conductor adicional
/// en un vehículo de otro titular (spec v2 §4.6).
///
/// El JSON del backend trae menos campos que en pólizas propias (no incluye
/// `numero`, `coverage_detail`, `cuota`, `estado`, `metadata`). Por eso es
/// una **entidad separada** de [Poliza] — no es un DTO, es otra cosa
/// conceptualmente (cobertura propia vs participación en cobertura ajena).
class SharedRisk {
  const SharedRisk({
    required this.polizaId,
    required this.riskId,
    required this.label,
    required this.patente,
    required this.titular,
    required this.company,
    required this.coverage,
    required this.sumAsegurada,
    required this.vigencia,
    this.pasDelTitular,
  });

  /// ID de la póliza vigente del Risk compartido. Puede venir null si el
  /// titular no tiene póliza vigente en el momento del fetch.
  final int? polizaId;
  final int riskId;
  final String label;
  final String patente;
  final String titular;
  final String? company;
  final String? coverage;
  final num? sumAsegurada;
  final DateTime? vigencia;

  /// PAS del titular del vehículo, no el propio del usuario.
  final SharedRiskPas? pasDelTitular;

  factory SharedRisk.fromJson(Map<String, dynamic> json) {
    return SharedRisk(
      polizaId: json['id'] as int?,
      riskId: json['risk_id'] as int,
      label: json['label'] as String,
      patente: json['patente'] as String,
      titular: json['titular'] as String,
      company: json['company'] as String?,
      coverage: json['coverage'] as String?,
      sumAsegurada: _parseOptionalNum(json['sum_asegurada']),
      vigencia: _parseOptionalDate(json['vigencia'] as String?),
      pasDelTitular: json['pas'] == null
          ? null
          : SharedRiskPas.fromJson(json['pas'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': polizaId,
        'risk_id': riskId,
        'label': label,
        'patente': patente,
        'titular': titular,
        'company': company,
        'coverage': coverage,
        'sum_asegurada': sumAsegurada?.toString(),
        'vigencia': vigencia?.toIso8601String().substring(0, 10),
        'pas': pasDelTitular?.toJson(),
      };
}

/// PAS embebido en un [SharedRisk] — shape distinto al [Pas] del bloque
/// principal (solo nombre y teléfono, sin matrícula ni id).
class SharedRiskPas {
  const SharedRiskPas({required this.name, required this.phone});

  final String name;
  final String phone;

  factory SharedRiskPas.fromJson(Map<String, dynamic> json) {
    return SharedRiskPas(
      name: json['name'] as String,
      phone: json['phone'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone};

  String get waMePhone => phone.replaceAll(RegExp(r'[^0-9]'), '');
}

num? _parseOptionalNum(Object? value) {
  if (value == null) return null;
  if (value is num) return value;
  if (value is String) return num.parse(value);
  throw FormatException('Valor numérico inválido: $value');
}

DateTime? _parseOptionalDate(String? value) {
  if (value == null) return null;
  return DateTime.parse(value);
}
