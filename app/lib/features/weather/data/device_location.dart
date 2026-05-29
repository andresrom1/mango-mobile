import 'package:geolocator/geolocator.dart';

import '../application/acp_message_processor.dart';

/// Lee la ubicación actual del device para el point-in-polygon on-device.
///
/// **El GPS nunca sale del teléfono** (spec v2 §4.4): esta función solo se usa
/// localmente para comparar contra el polígono del aviso. Nada se envía al backend.
///
/// Devuelve null (en vez de lanzar) ante cualquier impedimento — sin servicio
/// de ubicación, sin permiso, o timeout. El processor trata null como
/// "no se pudo decidir" y reintenta en la próxima entrega del aviso.
///
/// En el isolate de background no se puede pedir permiso interactivo: si el
/// permiso no fue otorgado antes, devolvemos null silenciosamente.
Future<DeviceLocation?> getDeviceLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    // Timeout corto: el push silencioso da poco tiempo de CPU. Si el fix tarda,
    // caemos al último conocido antes de rendirnos.
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return (lat: pos.latitude, lon: pos.longitude);
    } on Object {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) return null;
      return (lat: last.latitude, lon: last.longitude);
    }
  } on Object {
    return null;
  }
}
