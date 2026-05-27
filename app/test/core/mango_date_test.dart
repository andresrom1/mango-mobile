import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/core/utils/mango_date.dart';

void main() {
  group('fmtDateDots', () {
    test('formatea con puntos y padding de dos dígitos', () {
      expect(fmtDateDots(DateTime(2026, 5, 9)), '09.05.2026');
      expect(fmtDateDots(DateTime(2026, 12, 15)), '15.12.2026');
    });
  });

  group('daysUntil', () {
    test('hoy es 0', () {
      final now = DateTime.now();
      expect(daysUntil(DateTime(now.year, now.month, now.day)), 0);
    });

    test('futuro es positivo, pasado negativo', () {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(daysUntil(tomorrow), 1);
      expect(daysUntil(yesterday), -1);
    });

    test('ignora la hora del día (date-only)', () {
      final now = DateTime.now();
      final laterToday = DateTime(now.year, now.month, now.day, 23, 59);
      expect(daysUntil(laterToday), 0);
    });
  });

  group('monthName', () {
    test('short en mayúsculas', () {
      expect(monthName(1), 'ENE');
      expect(monthName(5), 'MAY');
      expect(monthName(12), 'DIC');
    });

    test('long en minúsculas', () {
      expect(monthName(5, short: false), 'mayo');
    });
  });

  group('spacedPatente', () {
    test('colapsa espacios múltiples y recorta', () {
      expect(spacedPatente('AE  428   LM'), 'AE 428 LM');
      expect(spacedPatente('  AG 112 PK '), 'AG 112 PK');
    });
  });
}
