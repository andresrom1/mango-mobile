import 'package:dio/dio.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/application/auth_controller.dart';
import '../../auth/domain/auth_state.dart';
import '../../weather/data/device_location.dart';
import '../data/active_tracking_store.dart';
import '../data/emergency_api.dart';
import '../domain/emergency_contact.dart';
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
    final api = ref.read(emergencyApiProvider);
    final contacts = await api.listContacts();

    final email = _email();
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
    final loc = await getDeviceLocation();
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
    // Escala el permiso a "always" (background) — el tracking corre con la app
    // cerrada. Si no lo concede, no podemos sostener el tracking.
    if (!await _ensureBackgroundLocation()) {
      return 'Para compartir tu ubicación en tiempo real necesitamos permiso de '
          'ubicación "todo el tiempo". Activalo en Ajustes.';
    }
    await FlutterForegroundTask.requestNotificationPermission();

    final loc = await getDeviceLocation();
    if (loc == null) return _noLocationError;

    try {
      final tracking =
          await ref.read(emergencyApiProvider).startTracking(loc.lat, loc.lon);

      final email = _email();
      if (email != null) {
        await ActiveTrackingStore(email: email).write(tracking);
      }
      await LocationTracker.start(tracking);

      final current = state.valueOrNull;
      state = AsyncData(
        current?.copyWith(activeTracking: tracking) ??
            EmergencyData(contacts: const [], activeTracking: tracking),
      );
      return null;
    } on DioException catch (e) {
      return _humanError(e);
    } on Object {
      return 'No pudimos activar el tracking. Probá de nuevo.';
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
      if (e.response?.statusCode != 404) error = _humanError(e);
    } on Object {
      error = 'Cortamos el envío en tu teléfono, pero no pudimos avisar al '
          'servidor. El enlace se desactiva solo en unos minutos.';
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

  Future<bool> _ensureBackgroundLocation() async {
    if (!await Permission.location.serviceStatus.isEnabled) return false;
    final fg = await Permission.location.request();
    if (!fg.isGranted) return false;
    final bg = await Permission.locationAlways.request();
    return bg.isGranted;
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
