import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/weather/domain/acp_payload.dart';

void main() {
  // Payload tal como lo arma el backend (FcmTopicPublisher): mapa plano de strings.
  Map<String, dynamic> validData() => {
        'type': 'acp',
        'id': 'urn:oid:test.abc',
        'msg_type': 'Alert',
        'event': 'TORMENTAS FUERTES',
        'severity': 'Severe',
        'expires_at': '2026-05-29T16:07:00-03:00',
        'area_desc': 'CÓRDOBA: PUNILLA',
        'polygon': '[[-31.40,-64.52],[-31.40,-64.47],[-31.44,-64.47],[-31.44,-64.52],[-31.40,-64.52]]',
        'instruction': 'Manténgase informado.',
      };

  group('AcpPayload.fromFcmData', () {
    test('parsea un payload válido', () {
      final acp = AcpPayload.fromFcmData(validData());

      expect(acp.id, 'urn:oid:test.abc');
      expect(acp.msgType, AcpMsgType.alert);
      expect(acp.severity, AcpSeverity.severe);
      expect(acp.event, 'TORMENTAS FUERTES');
      expect(acp.areaDesc, 'CÓRDOBA: PUNILLA');
      expect(acp.polygon, hasLength(5));
      expect(acp.polygon.first, [-31.40, -64.52]);
      expect(acp.instruction, 'Manténgase informado.');
    });

    test('parsea expires_at como DateTime', () {
      final acp = AcpPayload.fromFcmData(validData());
      expect(acp.expiresAt, DateTime.parse('2026-05-29T16:07:00-03:00'));
    });

    test('lanza si falta un campo obligatorio', () {
      final data = validData()..remove('id');
      expect(() => AcpPayload.fromFcmData(data), throwsFormatException);
    });

    test('lanza si el polígono tiene menos de 3 vértices', () {
      final data = validData()
        ..['polygon'] = '[[-31.40,-64.52],[-31.44,-64.47]]';
      expect(() => AcpPayload.fromFcmData(data), throwsFormatException);
    });

    test('lanza si el polígono no es JSON válido', () {
      final data = validData()..['polygon'] = 'no-es-json';
      expect(() => AcpPayload.fromFcmData(data), throwsA(isA<Object>()));
    });

    test('severidad desconocida cae a minor (conservador)', () {
      final data = validData()..['severity'] = 'Catastrophic';
      expect(AcpPayload.fromFcmData(data).severity, AcpSeverity.minor);
    });
  });

  group('AcpPayload.isExpired', () {
    test('true si expires_at es anterior a now', () {
      final acp = AcpPayload.fromFcmData(validData());
      expect(acp.isExpired(DateTime.parse('2026-05-29T17:00:00-03:00')), isTrue);
    });

    test('false si expires_at es posterior a now', () {
      final acp = AcpPayload.fromFcmData(validData());
      expect(acp.isExpired(DateTime.parse('2026-05-29T15:00:00-03:00')), isFalse);
    });
  });

  group('AcpPayload.areaDescOrdered', () {
    AcpPayload withArea(String area) =>
        AcpPayload.fromFcmData(validData()..['area_desc'] = area);

    test('invierte "PROVINCIA: DEPTO." a "DEPTO, PROVINCIA"', () {
      expect(withArea('CÓRDOBA: PUNILLA.').areaDescOrdered, 'PUNILLA, CÓRDOBA');
    });

    test('mantiene la lista de departamentos y agrega la provincia al final', () {
      expect(
        withArea('FORMOSA: PATINO - PILAGAS - PIRANE.').areaDescOrdered,
        'PATINO - PILAGAS - PIRANE, FORMOSA',
      );
    });

    test('sin separador ":" devuelve tal cual sin el punto final', () {
      expect(withArea('ZONA INDETERMINADA.').areaDescOrdered, 'ZONA INDETERMINADA');
    });

    test('vacío devuelve vacío', () {
      expect(withArea('').areaDescOrdered, '');
    });
  });

  group('AcpPayload.instructionText / hasInstruction', () {
    AcpPayload withInstruction(String i) =>
        AcpPayload.fromFcmData(validData()..['instruction'] = i);

    test('placeholder "---" del SMN se trata como vacío', () {
      final acp = withInstruction('---');
      expect(acp.instructionText, '');
      expect(acp.hasInstruction, isFalse);
    });

    test('guiones y espacios sueltos también son vacío', () {
      expect(withInstruction(' -- ').hasInstruction, isFalse);
      expect(withInstruction('   ').hasInstruction, isFalse);
    });

    test('instrucción real se conserva', () {
      final acp = withInstruction('Movete a cubierto.');
      expect(acp.instructionText, 'Movete a cubierto.');
      expect(acp.hasInstruction, isTrue);
    });
  });

  group('AcpSeverity orden', () {
    test('extreme > severe > moderate > minor por index', () {
      expect(AcpSeverity.extreme.index, greaterThan(AcpSeverity.severe.index));
      expect(AcpSeverity.severe.index, greaterThan(AcpSeverity.moderate.index));
      expect(AcpSeverity.moderate.index, greaterThan(AcpSeverity.minor.index));
    });
  });
}
