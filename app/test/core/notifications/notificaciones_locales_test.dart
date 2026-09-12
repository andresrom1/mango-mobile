import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/core/notifications/notificaciones_locales.dart';

void main() {
  group('rutaDeNotificacion', () {
    // El plugin de notificaciones locales es un singleton con un solo callback
    // de tap para toda la app, así que el payload es lo único que distingue de
    // cuál notificación vino el tap. Esta función es ese ruteo.

    test('payload del ACP → pestaña Alertas', () {
      expect(rutaDeNotificacion(payloadNotificacionAcp), '/alertas');
    });

    test('payload de documento de póliza → Inicio', () {
      expect(rutaDeNotificacion(payloadNotificacionDocumento), '/inicio');
    });

    test('los dos payloads conocidos no colisionan', () {
      expect(payloadNotificacionAcp, isNot(payloadNotificacionDocumento));
      expect(
        rutaDeNotificacion(payloadNotificacionAcp),
        isNot(rutaDeNotificacion(payloadNotificacionDocumento)),
      );
    });

    test('payload desconocido → null, no navega a ningún lado', () {
      expect(rutaDeNotificacion('otra_cosa'), isNull);
    });

    test('payload vacío → null', () {
      expect(rutaDeNotificacion(''), isNull);
    });

    // La notificación puede no traer payload: el plugin devuelve null tanto si
    // no se seteó como si el launch details no lo conserva. No tiene que
    // navegar a un default.
    test('sin payload → null', () {
      expect(rutaDeNotificacion(null), isNull);
    });
  });
}
