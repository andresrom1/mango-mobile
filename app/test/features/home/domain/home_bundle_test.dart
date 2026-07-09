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

      expect(bundle.polizasPropias, hasLength(2));
      final corolla = bundle.polizasPropias.first;
      expect(corolla.label, 'Toyota Corolla 2021');
      expect(corolla.sumAsegurada, 14200000);
      expect(corolla.cuota, 78450);
      expect(corolla.estado, PolizaEstado.vigente);
      expect(corolla.metadata.marca, 'Toyota');
      expect(corolla.metadata.year, 2021);

      expect(bundle.riesgosCompartidos, hasLength(1));
      final honda = bundle.riesgosCompartidos.first;
      expect(honda.polizaId, 1);
      expect(honda.titular, 'Tomás Iglesias');
      expect(honda.sumAsegurada, 12800000);
      expect(honda.pasDelTitular, isNull); // En el seed actual el titular no tiene PAS.
    });

    test('parsea una póliza real ingerida con campos nullable en null', () {
      // Datos de cartera/PDF: sin patente en metadata, sin numero, sin
      // coverage_detail ni cuota. El backend los emite null (columnas nullable);
      // el modelo debe tolerarlos sin lanzar (regresión de "Algo se cortó").
      final bundle = HomeBundle.fromJson(raw);
      final gol = bundle.polizasPropias[1];

      expect(gol.label, 'Volkswagen Gol Trend 2018');
      expect(gol.company, 'Sancor Seguros');
      expect(gol.sumAsegurada, 9800000);
      expect(gol.patente, isNull);
      expect(gol.numero, isNull);
      expect(gol.coverageDetail, isNull);
      expect(gol.cuota, isNull);
      expect(gol.metadata.patente, isNull);
      expect(gol.metadata.marca, 'Volkswagen');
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
          'pas': null,
        }
      ];

      final bundle = HomeBundle.fromJson(mutated);
      expect(bundle.riesgosCompartidos, isEmpty);
    });

    test('pas con matricula y phone en null no rompe el parseo', () {
      // Shape real de prod: el PAS puede venir sin matrícula ni teléfono
      // cargados (regresión de "Algo se cortó" — el cast estricto lanzaba).
      final mutated = Map<String, dynamic>.from(raw);
      mutated['pas'] = {
        'id': 1,
        'name': 'Andrés',
        'matricula': null,
        'phone': null,
        'avatar_url': null,
      };

      final bundle = HomeBundle.fromJson(mutated);
      expect(bundle.pas, isNotNull);
      expect(bundle.pas!.name, 'Andrés');
      expect(bundle.pas!.matricula, isNull);
      expect(bundle.pas!.phone, isNull);
      expect(bundle.pas!.waMePhone, isNull);
    });

    test('pas null no rompe el parseo', () {
      final mutated = Map<String, dynamic>.from(raw);
      mutated['pas'] = null;
      final bundle = HomeBundle.fromJson(mutated);
      expect(bundle.pas, isNull);
      expect(bundle.polizasPropias, hasLength(2));
    });
  });
}
