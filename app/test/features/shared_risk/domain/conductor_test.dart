import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/shared_risk/domain/conductor.dart';

void main() {
  group('Conductor.fromJson', () {
    test('parsea la fila del backend con nombre', () {
      final c = Conductor.fromJson({
        'id': 7,
        'shared_with_email': 'sofia@example.com',
        'name': 'Sofía',
        'status': 'pendiente',
      });

      expect(c.id, 7);
      expect(c.email, 'sofia@example.com');
      expect(c.name, 'Sofía');
      expect(c.status, 'pendiente');
      expect(c.displayName, 'Sofía');
    });

    test('displayName cae al email cuando no hay nombre', () {
      final c = Conductor.fromJson({
        'id': 1,
        'shared_with_email': 'juan@example.com',
        'name': null,
        'status': 'pendiente',
      });

      expect(c.displayName, 'juan@example.com');
    });

    test('displayName ignora un nombre en blanco', () {
      final c = Conductor.fromJson({
        'id': 2,
        'shared_with_email': 'ana@example.com',
        'name': '   ',
        'status': 'pendiente',
      });

      expect(c.displayName, 'ana@example.com');
    });

    test('status default es pendiente si falta', () {
      final c = Conductor.fromJson({
        'id': 3,
        'shared_with_email': 'x@example.com',
      });

      expect(c.status, 'pendiente');
    });
  });
}
