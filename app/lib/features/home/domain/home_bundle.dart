import 'dart:convert';

import 'pas.dart';
import 'poliza.dart';
import 'shared_risk.dart';

/// Respuesta completa de `GET /polizas`. Mantiene el orden que llega del
/// backend (pólizas propias ya vienen ordenadas por `sum_asegurada` desc,
/// ver `PolizasController::polizasPropias`).
///
/// Los [SharedRisk] sin `polizaId` se filtran al construirse: sin póliza
/// vigente no hay cobertura que mostrar y la card sería puro placeholder
/// (regla "cero datos inventados").
class HomeBundle {
  const HomeBundle({
    required this.pas,
    required this.polizasPropias,
    required this.riesgosCompartidos,
  });

  /// PAS único del cliente. Puede ser null si el customer no tiene PAS
  /// asignado o si el MobileAccount aún no resolvió Customer.
  final Pas? pas;
  final List<Poliza> polizasPropias;
  final List<SharedRisk> riesgosCompartidos;

  bool get isEmpty => polizasPropias.isEmpty && riesgosCompartidos.isEmpty;

  factory HomeBundle.fromJson(Map<String, dynamic> json) {
    final rawShared = (json['riesgos_compartidos'] as List<dynamic>?) ?? const [];
    final shared = rawShared
        .cast<Map<String, dynamic>>()
        .map(SharedRisk.fromJson)
        .where((sr) => sr.polizaId != null)
        .toList(growable: false);

    final rawPropias = (json['polizas_propias'] as List<dynamic>?) ?? const [];
    final propias = rawPropias
        .cast<Map<String, dynamic>>()
        .map(Poliza.fromJson)
        .toList(growable: false);

    return HomeBundle(
      pas: json['pas'] == null
          ? null
          : Pas.fromJson(json['pas'] as Map<String, dynamic>),
      polizasPropias: propias,
      riesgosCompartidos: shared,
    );
  }

  Map<String, dynamic> toJson() => {
        'pas': pas?.toJson(),
        'polizas_propias': polizasPropias.map((p) => p.toJson()).toList(),
        'riesgos_compartidos':
            riesgosCompartidos.map((s) => s.toJson()).toList(),
      };

  String toCacheBlob() => jsonEncode(toJson());

  factory HomeBundle.fromCacheBlob(String blob) =>
      HomeBundle.fromJson(jsonDecode(blob) as Map<String, dynamic>);
}
