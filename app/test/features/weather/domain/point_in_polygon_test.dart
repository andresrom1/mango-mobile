import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/weather/domain/point_in_polygon.dart';

void main() {
  group('pointInPolygon — ray-casting', () {
    // Polígono de Villa Carlos Paz usado por `smn:test-push` (rectángulo ~5km).
    // Vértices [lat, lon], cerrado.
    const carlosPaz = <List<double>>[
      [-31.40, -64.52],
      [-31.40, -64.47],
      [-31.44, -64.47],
      [-31.44, -64.52],
      [-31.40, -64.52],
    ];

    test('un punto en el centro del polígono da true', () {
      // Centro aproximado de Carlos Paz.
      expect(pointInPolygon(-31.42, -64.495, carlosPaz), isTrue);
    });

    test('un punto lejos (Villa María) da false', () {
      expect(pointInPolygon(-32.41, -63.23, carlosPaz), isFalse);
    });

    test('un punto apenas fuera de un borde da false', () {
      // Latitud al norte del borde superior (-31.40).
      expect(pointInPolygon(-31.39, -64.495, carlosPaz), isFalse);
      // Longitud al este del borde derecho (-64.47).
      expect(pointInPolygon(-31.42, -64.46, carlosPaz), isFalse);
    });

    test('polígono con menos de 3 vértices siempre da false', () {
      expect(pointInPolygon(-31.42, -64.495, const [
        [-31.40, -64.52],
        [-31.44, -64.47],
      ]), isFalse);
    });

    test('funciona con polígono cóncavo (forma de L)', () {
      // L: cuadrante superior-derecho recortado.
      const lShape = <List<double>>[
        [0, 0],
        [0, 4],
        [2, 4],
        [2, 2],
        [4, 2],
        [4, 0],
        [0, 0],
      ];
      // Dentro del brazo inferior.
      expect(pointInPolygon(1, 1, lShape), isTrue);
      // En el hueco recortado.
      expect(pointInPolygon(3, 3, lShape), isFalse);
    });

    test('polígono real del SMN (Formosa, 9 vértices)', () {
      // Polígono real del fixture cap_2026_05_29_1407.xml (primer = último vértice).
      const formosa = <List<double>>[
        [-24.63, -59.11],
        [-25.33, -59.23],
        [-25.58, -58.73],
        [-25.50, -58.22],
        [-25.06, -57.96],
        [-24.95, -58.23],
        [-24.99, -58.32],
        [-24.85, -58.44],
        [-24.63, -59.11],
      ];
      // Punto interior aproximado (centro de la mancha sur del polígono).
      expect(pointInPolygon(-25.4, -58.7, formosa), isTrue);
      // Buenos Aires, claramente fuera.
      expect(pointInPolygon(-34.6, -58.4, formosa), isFalse);
    });
  });
}
