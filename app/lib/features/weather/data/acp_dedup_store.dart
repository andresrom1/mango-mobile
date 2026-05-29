import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Dedup de avisos ACP en el cliente, persistido en SharedPreferences.
///
/// El mismo `cap:identifier` puede llegar varias veces (el push es a topic y
/// el aviso se reenvía mientras sigue vigente, además de los reintentos de FCM
/// y la doble entrega foreground/background). Guardamos los ids ya notificados
/// con su `expires_at`; al consultar, podamos los vencidos para que el set no
/// crezca sin límite. El TTL es el propio vencimiento del aviso.
///
/// Se accede tanto desde el isolate principal como desde el isolate de
/// background de FCM, por eso no depende de Riverpod: cada llamada abre su
/// propia instancia de SharedPreferences.
class AcpDedupStore {
  AcpDedupStore(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'weather.acp_seen';

  static Future<AcpDedupStore> open() async =>
      AcpDedupStore(await SharedPreferences.getInstance());

  /// True si el aviso ya fue notificado antes (y su TTL sigue vigente).
  ///
  /// [now] inyectable para testing determinístico.
  bool hasSeen(String id, {DateTime? now}) {
    now ??= DateTime.now();
    return _load(now).containsKey(id);
  }

  /// Marca el aviso como notificado. El TTL es su propio `expires_at`.
  ///
  /// Se llama **recién después** de disparar la notificación local: así un
  /// fallo transitorio de GPS o que el device esté fuera del polígono no
  /// suprime una re-entrega posterior del mismo aviso.
  void markSeen(String id, DateTime expiresAt, {DateTime? now}) {
    now ??= DateTime.now();
    final seen = _load(now);
    seen[id] = expiresAt.millisecondsSinceEpoch;
    _save(seen);
  }

  /// Lee el mapa id→expiresEpochMs descartando los ya vencidos.
  Map<String, int> _load(DateTime now) {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};

    final decoded = jsonDecode(raw);
    if (decoded is! Map) return {};

    final nowMs = now.millisecondsSinceEpoch;
    final result = <String, int>{};
    decoded.forEach((key, value) {
      if (value is int && value > nowMs) {
        result[key as String] = value;
      }
    });
    return result;
  }

  void _save(Map<String, int> seen) {
    _prefs.setString(_key, jsonEncode(seen));
  }
}
