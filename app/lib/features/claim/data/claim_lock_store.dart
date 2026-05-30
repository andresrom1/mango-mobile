import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/claim_report.dart';

/// Persiste el aviso de siniestro en SharedPreferences para el lock de 48hs.
///
/// Spec v2 §4.2: tras `POST /siniestro` la pantalla queda en Estado B durante
/// 48hs. La justificación es producto: la probabilidad de un segundo siniestro
/// en ese período es muy baja y el período cubre la gestión inicial con el PAS.
/// Cuando expira, la pantalla vuelve a Estado A automáticamente.
///
/// El nombre y teléfono del PAS se cachean acá (además del cache de Home)
/// para que Estado B siga renderizando aunque la app esté sin red al abrir.
///
/// Scope por email para no filtrar el aviso entre cuentas en un mismo device
/// (mismo patrón que `DocumentsRepository`).
class ClaimLockStore {
  ClaimLockStore({required this.email});

  final String email;

  /// 48hs — lock de Estado B (spec v2 §4.2).
  static const Duration lockDuration = Duration(hours: 48);

  String get _key => 'claim.last_report::$email';

  /// Lee el último reporte si sigue vigente (< 48hs). Si expiró, lo borra y
  /// devuelve null — la próxima entrada a la pantalla arranca limpia.
  Future<ClaimReport?> read({DateTime? now}) async {
    if (email.isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return null;

    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;

    final notifiedAt =
        DateTime.tryParse(decoded['notified_at'] as String? ?? '');
    if (notifiedAt == null) return null;

    final clock = now ?? DateTime.now();
    if (clock.difference(notifiedAt) >= lockDuration) {
      await prefs.remove(_key);
      return null;
    }

    return ClaimReport(
      pasName: decoded['pas_name'] as String? ?? '',
      pasPhone: decoded['pas_phone'] as String? ?? '',
      notifiedAt: notifiedAt,
    );
  }

  Future<void> write(ClaimReport report) async {
    if (email.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(report.toJson()));
  }

  Future<void> clear() async {
    if (email.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
