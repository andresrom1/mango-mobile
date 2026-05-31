import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/emergency/domain/emergency_contact.dart';

void main() {
  group('EmergencyContact.isValidPhone (E.164)', () {
    test('acepta un celular argentino válido', () {
      expect(EmergencyContact.isValidPhone('+5491134567890'), isTrue);
    });

    test('rechaza sin +', () {
      expect(EmergencyContact.isValidPhone('5491134567890'), isFalse);
    });

    test('rechaza con espacios o guiones (debe venir ya normalizado)', () {
      expect(EmergencyContact.isValidPhone('+54 9 11 3456 7890'), isFalse);
      expect(EmergencyContact.isValidPhone('+54-9-11'), isFalse);
    });

    test('rechaza si empieza en 0 tras el +', () {
      expect(EmergencyContact.isValidPhone('+0123456789'), isFalse);
    });

    test('rechaza demasiado corto y demasiado largo', () {
      expect(EmergencyContact.isValidPhone('+12345'), isFalse); // 5 dígitos
      expect(EmergencyContact.isValidPhone('+1234567890123456'), isFalse); // 16
    });
  });

  group('EmergencyContact json', () {
    test('fromJson parsea id/name/phone', () {
      final c = EmergencyContact.fromJson(
        {'id': 7, 'name': 'Mamá', 'phone': '+5491100000000'},
      );
      expect(c.id, 7);
      expect(c.name, 'Mamá');
      expect(c.phone, '+5491100000000');
    });

    test('toJson omite id cuando es null', () {
      const c = EmergencyContact(name: 'Pa', phone: '+5491100000000');
      expect(c.toJson().containsKey('id'), isFalse);
    });

    test('maxPerAccount es 3 (espeja el backend)', () {
      expect(EmergencyContact.maxPerAccount, 3);
    });
  });
}
