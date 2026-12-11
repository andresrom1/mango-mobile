import 'package:flutter/material.dart';

import '../../../shared/widgets/location_disclosure.dart';
import '../application/weather_permission_controller.dart';
import '../data/weather_prefs_store.dart';

Future<bool> activateWeatherLocation(
  BuildContext context,
  WeatherPermissionController controller,
) async {
  final prefs = await WeatherPrefsStore.open();
  if (!context.mounted) return false;
  if (!prefs.hasLocationConsent) {
    final accepted = await showLocationDisclosure(
      context,
      icon: Icons.thunderstorm_outlined,
      title: 'Activar alertas meteorológicas',
      description:
          'MANGO utiliza tu ubicación precisa, incluso cuando la '
          'aplicación está cerrada o no está en uso, para avisarte sobre '
          'fenómenos meteorológicos del Servicio Meteorológico Nacional '
          'que puedan afectar tu zona y ayudarte a proteger tus bienes.',
      detailTitle: 'Tu ubicación es privada',
      detail:
          'Para estas alertas, tu ubicación se procesa en tu teléfono '
          'y no se envía a nuestros servidores.',
      note:
          'Podés desactivar las alertas o cambiar el permiso de ubicación '
          'cuando quieras.\n\n'
          'Si iniciás un SOS con seguimiento, MANGO también usa tu ubicación '
          'con la pantalla bloqueada o mientras usás otra app. Durante ese '
          'seguimiento envía coordenadas a nuestros servidores para '
          'compartirlas mediante un enlace.',
      acceptLabel: 'Activar alertas',
    );
    if (!accepted || !context.mounted) return false;
  }
  return controller.request();
}
