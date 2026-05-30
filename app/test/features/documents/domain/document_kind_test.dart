import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/documents/domain/document_kind.dart';

void main() {
  group('DocKind — catálogo de documentos (Fase 5)', () {
    test('la licencia es el único documento personal', () {
      expect(DocKind.personalKinds, [DocKind.licencia]);
      expect(DocKind.licencia.isPersonal, isTrue);
      for (final k in DocKind.vehicleKinds) {
        expect(k.isPersonal, isFalse, reason: '$k no debería ser personal');
      }
    });

    test('los slots del vehículo están en el orden legal acordado', () {
      expect(DocKind.vehicleKinds, [
        DocKind.tarjetaVerde,
        DocKind.tarjetaCirculacion,
        DocKind.poliza,
        DocKind.vtv,
      ]);
    });

    test('solo la póliza es recomendada; el resto, obligatorio', () {
      expect(DocKind.poliza.status, DocStatus.recomendada);
      for (final k in DocKind.values.where((k) => k != DocKind.poliza)) {
        expect(k.status, DocStatus.obligatoria, reason: '$k debe ser obligatoria');
      }
    });

    test('títulos y subtítulos lockeados con el PAS', () {
      expect(DocKind.tarjetaVerde.title, 'Tarjeta verde o autorización');
      expect(DocKind.tarjetaVerde.subtitle,
          'Tarjeta verde, o autorización del titular');
      expect(DocKind.tarjetaCirculacion.title, 'Tarjeta de circulación');
      expect(DocKind.tarjetaCirculacion.subtitle, 'Art. 68 · Ley 24.449');
      expect(DocKind.poliza.subtitle, 'Por si te la piden en un control');
      expect(DocKind.vtv.title, 'VTV / RTO');
    });

    test('fromName hace round-trip con name', () {
      for (final k in DocKind.values) {
        expect(DocKind.fromName(k.name), k);
      }
    });
  });
}
