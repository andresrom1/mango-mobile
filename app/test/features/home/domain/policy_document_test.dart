import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/home/domain/policy_document.dart';

void main() {
  group('PolicyDocument.fromJson', () {
    test('parsea kind, url y captured_at del contrato (doc v3 §1.3)', () {
      final doc = PolicyDocument.fromJson({
        'kind': 'circulation-card',
        'url': 'https://r2.example/signed?token=abc',
        'captured_at': '2026-06-19T12:00:00+00:00',
      });

      expect(doc.kind, PolicyDocumentKind.circulationCard);
      expect(doc.kind.label, 'Cédula de circulación');
      expect(doc.url, 'https://r2.example/signed?token=abc');
      expect(doc.capturedAt, DateTime.utc(2026, 6, 19, 12));
    });

    test('un kind desconocido cae en otro, no rompe', () {
      final doc = PolicyDocument.fromJson({
        'kind': 'algo-nuevo-del-backend',
        'url': 'https://r2.example/x',
        'captured_at': '2026-06-19T12:00:00+00:00',
      });

      expect(doc.kind, PolicyDocumentKind.otro);
      expect(doc.kind.label, 'Otro');
    });
  });

  group('PolicyDocumentKind', () {
    test('mapea cada kind del contrato a su label en español', () {
      expect(PolicyDocumentKind.fromWire('poliza').label, 'Póliza');
      expect(PolicyDocumentKind.fromWire('certificado').label,
          'Certificado de cobertura');
      expect(PolicyDocumentKind.fromWire('endoso').label, 'Endoso');
      expect(PolicyDocumentKind.fromWire('cupon').label, 'Cupón de pago');
      expect(PolicyDocumentKind.fromWire('circulation-card').label,
          'Cédula de circulación');
      expect(PolicyDocumentKind.fromWire('otro').label, 'Otro');
    });
  });
}
