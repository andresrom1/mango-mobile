import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/claim/domain/claim_report.dart';

void main() {
  group('ClaimReport.fromJson', () {
    test('parsea PAS completo', () {
      final report = ClaimReport.fromJson({
        'pas': {'name': 'Andrés Romero', 'phone': '+5491100000000'},
        'notified_at': '2026-07-09T12:00:00-03:00',
      });

      expect(report.pasName, 'Andrés Romero');
      expect(report.pasPhone, '+5491100000000');
    });

    // Regresión: el PAS asignado existe pero su registro no tiene teléfono
    // cargado. El backend responde 200 con `phone: null`. Antes esto reventaba
    // el cast no-nullable y caía en el catch genérico ("Algo se cortó").
    test('PAS sin teléfono no revienta el parseo — phone queda null', () {
      final report = ClaimReport.fromJson({
        'pas': {'name': 'Andrés Romero', 'phone': null},
        'notified_at': '2026-07-09T12:00:00-03:00',
      });

      expect(report.pasName, 'Andrés Romero');
      expect(report.pasPhone, isNull);
    });

    test('objeto pas ausente no revienta — name vacío, phone null', () {
      final report = ClaimReport.fromJson({
        'notified_at': '2026-07-09T12:00:00-03:00',
      });

      expect(report.pasName, '');
      expect(report.pasPhone, isNull);
    });
  });
}
