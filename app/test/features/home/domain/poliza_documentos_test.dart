import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/home/domain/poliza.dart';

/// Campo aditivo `tiene_documentos` (doc v3 §1.2): true cuando el backend lo
/// manda, false por defecto si falta (cache vieja, antes de F1).
void main() {
  Map<String, dynamic> baseJson() => {
        'id': 7,
        'risk_id': 3,
        'label': 'Volkswagen Amarok',
        'patente': 'AG217OC',
        'numero': '1822203',
        'company': 'Triunfo',
        'coverage': 'C – Robo e Incendio',
        'coverage_detail': 'detalle',
        'sum_asegurada': '35000000.00',
        'cuota': '61849.00',
        'estado': 'vigente',
        'metadata': {
          'uso': 'particular',
          'year': 2022,
          'marca': 'Volkswagen',
          'modelo': 'Amarok',
          'patente': 'AG217OC',
          'version': 'V6',
          'combustible': 'diesel',
          'codigo_postal': '1426',
        },
      };

  test('parsea tiene_documentos cuando viene true', () {
    final poliza = Poliza.fromJson({...baseJson(), 'tiene_documentos': true});
    expect(poliza.tieneDocumentos, isTrue);
  });

  test('default false cuando el campo no está (cache vieja)', () {
    final poliza = Poliza.fromJson(baseJson());
    expect(poliza.tieneDocumentos, isFalse);
  });

  test('round-trip por toJson preserva el flag', () {
    final poliza = Poliza.fromJson({...baseJson(), 'tiene_documentos': true});
    final restored = Poliza.fromJson(poliza.toJson());
    expect(restored.tieneDocumentos, isTrue);
  });
}
