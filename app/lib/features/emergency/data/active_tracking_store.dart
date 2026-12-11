import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/emergency_tracking.dart';

/// Persiste el tracking activo del Estado 2 en SharedPreferences.
///
/// Permite restaurar el estado "estás compartiendo tu ubicación" al reabrir la
/// app (el foreground service puede seguir corriendo aunque la UI se haya
/// cerrado). Al leer, si el tracking ya venció (4hs), lo borra y devuelve null.
///
/// Scope por email para no filtrar el tracking entre cuentas en un mismo device
/// (mismo patrón que [ClaimLockStore] y `DocumentsRepository`).
class ActiveTrackingStore {
  ActiveTrackingStore({required this.email});

  final String email;

  String get _key => 'emergency.active_tracking::$email';

  String get _consentKey => 'emergency.location_consent::$email';

  Future<bool> hasLocationConsent() async =>
      (await SharedPreferences.getInstance()).getBool(_consentKey) ?? false;

  Future<bool> acceptLocation() async =>
      (await SharedPreferences.getInstance()).setBool(_consentKey, true);

  Future<void> clearLocationConsent() async =>
      (await SharedPreferences.getInstance()).remove(_consentKey);

  Future<EmergencyTracking?> read({DateTime? now}) async {
    if (email.isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return null;

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return null;

    final tracking = EmergencyTracking.fromJson(decoded);
    if (tracking.isExpired(now: now)) {
      await prefs.remove(_key);
      return null;
    }
    return tracking;
  }

  Future<void> write(EmergencyTracking tracking) async {
    if (email.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(tracking.toJson()));
  }

  Future<void> clear() async {
    if (email.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
