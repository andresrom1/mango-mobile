import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/home/domain/home_bundle.dart';
import 'package:mango_mobile/features/home/domain/poliza.dart';

void main() {
  group('HomeBundle.fromJson — fixture real del seed', () {
    late Map<String, dynamic> raw;

    setUpAll(() {
      final file = File('test/fixtures/polizas_response.json');
      raw = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    });

    test('parsea pas, póliza propia y riesgo compartido', () {
      final bundle = HomeBundle.fromJson(raw);

      expect(bundle.pas, isNotNull);
      expect(bundle.pas!.id, 1);
      expect(bundle.pas!.matricula, '88.241');
      expect(bundle.pas!.waMePhone, '5493516280778');

      expect(bundle.polizasPropias, hasLength(1));
      final corolla = bundle.polizasPropias.first;
      expect(corolla.label, 'Toyota Corolla 2021');
      expect(corolla.sumAsegurada, 14200000);
      expect(corolla.cuota, 78450);
      expect(corolla.estado, PolizaEstado.vigente);
      expect(corolla.vigencia, DateTime(2026, 11, 29));
      expect(corolla.metadata.marca, 'Toyota');
      expect(corolla.metadata.year, 2021);

      expect(bundle.riesgosCompartidos, hasLength(1));
      final honda = bundle.riesgosCompartidos.first;
      expect(honda.polizaId, 1);
      expect(honda.titular, 'Tomás Iglesias');
      expect(honda.sumAsegurada, 12800000);
      expect(honda.pasDelTitular, isNull); // En el seed actual el titular no tiene PAS.
    });

    test('round-trip JSON → cache blob → JSON es estable', () {
      final bundle = HomeBundle.fromJson(raw);
      final blob = bundle.toCacheBlob();
      final restored = HomeBundle.fromCacheBlob(blob);

      expect(restored.polizasPropias.first.numero, bundle.polizasPropias.first.numero);
      expect(restored.riesgosCompartidos.first.patente,
          bundle.riesgosCompartidos.first.patente);
    });

    test('filtra riesgos compartidos sin póliza vigente', () {
      final mutated = Map<String, dynamic>.from(raw);
      mutated['riesgos_compartidos'] = [
        {
          'id': null,
          'risk_id': 99,
          'label': 'Ford Ka',
          'patente': 'XX 999 ZZ',
          'titular': 'Sin Póliza',
          'company': null,
          'coverage': null,
          'sum_asegurada': null,
          'vigencia': null,
          'pas': null,
        }
      ];

      final bundle = HomeBundle.fromJson(mutated);
      expect(bundle.riesgosCompartidos, isEmpty);
    });

    test('pas null no rompe el parseo', () {
      final mutated = Map<String, dynamic>.from(raw);
      mutated['pas'] = null;
      final bundle = HomeBundle.fromJson(mutated);
      expect(bundle.pas, isNull);
      expect(bundle.polizasPropias, hasLength(1));
    });
  });
}
