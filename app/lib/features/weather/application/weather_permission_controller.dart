import 'package:geolocator/geolocator.dart'
    show Geolocator, LocationAccuracyStatus;
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/weather_prefs_store.dart';

part 'weather_permission_controller.g.dart';

enum WeatherLocationStatus {
  unknown,
  consentRequired,
  serviceDisabled,
  denied,
  permanentlyDenied,
  approximate,
  whileInUseOnly,
  granted;

  bool get isUsable => this == WeatherLocationStatus.granted;
}

/// Comprueba el permiso efectivo sin abrir diálogos. Válido también desde FCM.
Future<WeatherLocationStatus> checkWeatherLocation(
  WeatherPrefsStore prefs,
) async {
  if (!prefs.hasLocationConsent) return WeatherLocationStatus.consentRequired;
  if (!await Geolocator.isLocationServiceEnabled()) {
    return WeatherLocationStatus.serviceDisabled;
  }
  final foreground = await Permission.location.status;
  if (foreground.isPermanentlyDenied) {
    return WeatherLocationStatus.permanentlyDenied;
  }
  if (!foreground.isGranted) return WeatherLocationStatus.denied;
  if (await Geolocator.getLocationAccuracy() !=
      LocationAccuracyStatus.precise) {
    return WeatherLocationStatus.approximate;
  }
  return await Permission.locationAlways.isGranted
      ? WeatherLocationStatus.granted
      : WeatherLocationStatus.whileInUseOnly;
}

@Riverpod(keepAlive: true)
class WeatherPermissionController extends _$WeatherPermissionController {
  @override
  Future<WeatherLocationStatus> build() async =>
      checkWeatherLocation(await WeatherPrefsStore.open());

  Future<void> refresh() async {
    state = AsyncData(
      await checkWeatherLocation(await WeatherPrefsStore.open()),
    );
  }

  Future<bool> request() async {
    final prefs = await WeatherPrefsStore.open();
    if (!prefs.hasLocationConsent && !await prefs.acceptLocation()) {
      return false;
    }

    var status = await checkWeatherLocation(prefs);
    if (status == WeatherLocationStatus.denied) {
      await Permission.location.request();
      status = await checkWeatherLocation(prefs);
    } else if (status == WeatherLocationStatus.approximate ||
        status == WeatherLocationStatus.permanentlyDenied) {
      await openAppSettings();
    } else if (status == WeatherLocationStatus.serviceDisabled) {
      await Geolocator.openLocationSettings();
    }

    if (status == WeatherLocationStatus.whileInUseOnly) {
      await Permission.locationAlways.request();
    }
    await refresh();
    return true;
  }
}
