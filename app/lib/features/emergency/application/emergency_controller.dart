import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:geolocator/geolocator.dart' show Geolocator, LocationAccuracy, LocationAccuracyStatus;
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/application/auth_controller.dart';
import '../../auth/domain/auth_state.dart';
import '../../weather/data/device_location.dart';
import '../data/active_tracking_store.dart';
import '../data/emergency_api.dart';
import '../domain/emergency_contact.dart';
import '../domain/emergency_tracking.dart';
import 'emergency_state.dart';
import 'location_tracker.dart';

part 'emergency_controller.g.dart';

/// Orquesta "Necesito Ayuda" (spec v2 §4.3): CRUD de contactos + los 4 estados.
///
/// Los métodos de acción devuelven `null` si salió todo bien, o un mensaje de
/// error en voz de marca para mostrar como snackbar. El estado (contactos +
/// tracking activo) se mantiene como fuente de verdad en el provider.
@Riverpod(keepAlive: true)
class EmergencyController extends _$EmergencyController {
  @override
  Future<EmergencyData> build() async {
    final auth = ref.watch(authControllerProvider);
    if (auth is! AuthAuthenticated) return EmergencyData(contacts: const []);

    final contacts = await ref.read(emergencyApiProvider).listContacts();
    final email = auth.user.email;
    final active =
        email == null ? null : await ActiveTrackingStore(email: email).read();

    return EmergencyData(contacts: contacts, activeTracking: active);
  }

  // ─── Contactos ──────────────────────────────────────────────────────────

  Future<String?> addContact(String name, String phone) async {
    final data = state.valueOrNull;
    if (data != null && !data.canAddContact) {
      return 'Ya tenés el máximo de ${EmergencyContact.maxPerAccount} contactos.';
    }
    if (!EmergencyContact.isValidPhone(phone)) {
      return 'El teléfono tiene que estar en formato internacional (+54 9...).';
    }
    return _mutateContacts(() async {
      await ref.read(emergencyApiProvider).createContact(name.trim(), phone.trim());
    });
  }

  Future<String?> editContact(int id, String name, String phone) async {
    if (!EmergencyContact.isValidPhone(phone)) {
      return 'El teléfono tiene que estar en formato internacional (+54 9...).';
    }
    return _mutateContacts(() async {
      await ref.read(emergencyApiProvider).updateContact(id, name.trim(), phone.trim());
    });
  }

  Future<String?> removeContact(int id) {
    return _mutateContacts(() async {
      await ref.read(emergencyApiProvider).deleteContact(id);
    });
  }

  /// Corre [op] (un cambio en el backend) y recarga la lista de contactos.
  Future<String?> _mutateContacts(Future<void> Function() op) async {
    try {
      await op();
      final contacts = await ref.read(emergencyApiProvider).listContacts();
      final current = state.valueOrNull;
      state = AsyncData(
        current?.copyWith(contacts: contacts) ??
            EmergencyData(contacts: contacts),
      );
      return null;
    } on DioException catch (e) {
      return _humanError(e);
    } on Object {
      return 'Algo se cortó. Probá de nuevo.';
    }
  }

  // ─── Estado 1: estoy bien ────────────────────────────────────────────────

  Future<String?> sendImBien() async {
    if (!await canUseLocation()) return _noLocationError;
    final loc = await getDeviceLocation(accuracy: LocationAccuracy.high);
    if (loc == null) return _noLocationError;
    try {
      await ref.read(emergencyApiProvider).notifyImBien(loc.lat, loc.lon);
      return null;
    } on DioException catch (e) {
      return _humanError(e);
    } on Object {
      return 'No pudimos avisar a tus contactos. Probá de nuevo.';
    }
  }

  // ─── Estado 2: necesito que vengas ───────────────────────────────────────

  Future<String?> startSharing() async {
    if (!await canUseLocation(tracking: true)) {
      return Platform.isAndroid
          ? 'Para compartir tu ubicación, habilitá la ubicación precisa mientras usás Mango.'
          : 'Para compartir tu ubicación, habilitá la ubicación precisa todo el tiempo.';
    }
    await FlutterForegroundTask.requestNotificationPermission();

    final loc = await getDeviceLocation(accuracy: LocationAccuracy.high);
    if (loc == null) return _noLocationError;

    final email = _email();
    if (email == null) return 'Volvé a iniciar sesión para compartir tu ubicación.';
    final api = ref.read(emergencyApiProvider);
    final store = ActiveTrackingStore(email: email);
    EmergencyTracking? tracking;
    try {
      tracking = await api.startTracking(loc.lat, loc.lon);
      if (email != _email() || !await LocationTracker.start(tracking)) {
        throw StateError('No se inició el servicio de ubicación');
      }
      await store.write(tracking);

      final current = state.valueOrNull;
      state = AsyncData(
        current?.copyWith(activeTracking: tracking) ??
            EmergencyData(contacts: const [], activeTracking: tracking),
      );
      return null;
    } on Object catch (error) {
      if (tracking != null && email == _email()) {
        await LocationTracker.stop();
        await store.clear();
        try {
          await api.revokeTracking(tracking.token);
        } on DioException {
          return _revocationPending;
        }
      }
      return error is DioException
          ? _humanError(error)
          : 'No pudimos activar el seguimiento. Probá de nuevo.';
    }
  }

  // ─── Estado 4: dejar de compartir ────────────────────────────────────────

  Future<String?> stopSharing() async {
    final tracking = state.valueOrNull?.activeTracking;
    if (tracking == null) return null;

    // Frenamos el servicio primero: aunque falle el DELETE (sin red), dejamos
    // de exponer posición desde el device.
    await LocationTracker.stop();

    final email = _email();
    if (email != null) {
      await ActiveTrackingStore(email: email).clear();
    }

    String? error;
    try {
      await ref.read(emergencyApiProvider).revokeTracking(tracking.token);
    } on DioException catch (e) {
      // 404 = ya estaba revocado/vencido: lo damos por bueno.
      if (e.response?.statusCode != 404) error = _revocationPending;
    } on Object {
      error = _revocationPending;
    }

    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(current.copyWith(clearTracking: true));
    }
    return error;
  }

  /// Re-evalúa el estado (p. ej. al resume de la app: el tracking pudo expirar).
  void refresh() => ref.invalidateSelf();

  // ─── Permisos ────────────────────────────────────────────────────────────

  static const _revocationPending = 'El teléfono dejó de enviar tu ubicación. '
      'El enlace puede seguir accesible hasta su vencimiento.';

  Future<bool> hasLocationConsent() async {
    final email = _email();
    return email != null && await ActiveTrackingStore(email: email).hasLocationConsent();
  }

  Future<bool> acceptLocation() async {
    final email = _email();
    return email != null && await ActiveTrackingStore(email: email).acceptLocation();
  }

  Future<bool> canUseLocation({bool tracking = false}) async {
    if (!await hasLocationConsent() || !await Geolocator.isLocationServiceEnabled()) {
      return false;
    }
    if (!await Permission.location.isGranted ||
        await Geolocator.getLocationAccuracy() != LocationAccuracyStatus.precise) {
      return false;
    }
    // En Android, el servicio de primer plano mantiene el acceso después
    // de iniciarse con Mango visible y ubicación precisa en uso.
    return !tracking ||
        Platform.isAndroid ||
        await Permission.locationAlways.isGranted;
  }

  Future<void> requestLocation() async {
    if (!await hasLocationConsent()) return;
    if (!await Geolocator.isLocationServiceEnabled()) {
      await Geolocator.openLocationSettings();
      return;
    }

    final foreground = await Permission.location.request();
    if (foreground.isPermanentlyDenied ||
        (foreground.isGranted &&
            await Geolocator.getLocationAccuracy() != LocationAccuracyStatus.precise)) {
      await openAppSettings();
      return;
    }
    if (!Platform.isAndroid &&
        foreground.isGranted &&
        !await Permission.locationAlways.isGranted) {
      await Permission.locationAlways.request();
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  static const String _noLocationError =
      'No pudimos leer tu ubicación. Revisá que el GPS esté activo y el permiso '
      'concedido.';

  String? _email() {
    final auth = ref.read(authControllerProvider);
    return auth is AuthAuthenticated ? auth.user.email : null;
  }

  String _humanError(DioException e) {
    final code = e.response?.statusCode;
    if (code == 429) return 'Esperá un momento antes de reintentar.';
    if (code == 422) {
      final body = e.response?.data;
      if (body is Map && body['message'] is String) {
        return body['message'] as String;
      }
      return 'Revisá los datos e intentá de nuevo.';
    }
    return 'Algo se cortó. Probá de nuevo.';
  }
}
