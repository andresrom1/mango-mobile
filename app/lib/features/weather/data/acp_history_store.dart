import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/acp_payload.dart';

/// Una entrada del historial: el aviso + cuándo disparó la notificación local.
typedef AcpHistoryEntry = ({AcpPayload acp, DateTime firedAt});

/// Historial local de avisos que dispararon notificación en este device.
///
/// Solo se guardan los avisos que pasaron el point-in-polygon (es decir, los
/// que efectivamente eran relevantes para la ubicación del usuario). El backend
/// nunca conoce este historial — vive 100% on-device.
///
/// Lo escribe el isolate de background de FCM y lo lee la UI; por eso no depende
/// de Riverpod y, al leer desde la UI, hace `reload()` para ver lo que escribió
/// el otro isolate.
class AcpHistoryStore {
  AcpHistoryStore(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'weather.acp_history';

  /// Tope de entradas guardadas — alcanza para mostrar un historial razonable.
  static const _maxEntries = 50;

  static Future<AcpHistoryStore> open() async =>
      AcpHistoryStore(await SharedPreferences.getInstance());

  /// Abre releyendo de disco (para la UI, que corre en otro isolate que el
  /// handler de background que escribe el historial).
  static Future<AcpHistoryStore> openFresh() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return AcpHistoryStore(prefs);
  }

  /// Agrega un aviso disparado al frente del historial. Si ya existe el id, lo
  /// reemplaza (un Update del mismo aviso). Recorta a [_maxEntries].
  Future<void> add(AcpPayload acp, {DateTime? firedAt}) async {
    firedAt ??= DateTime.now();
    final entries = _loadRaw()..removeWhere((e) => e['id'] == acp.id);
    entries.insert(0, {...acp.toJson(), 'fired_at': firedAt.toIso8601String()});
    if (entries.length > _maxEntries) {
      entries.removeRange(_maxEntries, entries.length);
    }
    await _prefs.setString(_key, jsonEncode(entries));
  }

  /// Devuelve el historial, más nuevo primero.
  List<AcpHistoryEntry> all() {
    return _loadRaw()
        .map((e) => (
              acp: AcpPayload.fromJson(e),
              firedAt: DateTime.parse(e['fired_at'] as String),
            ))
        .toList();
  }

  /// Borra todo el historial local de avisos.
  Future<void> clear() async {
    await _prefs.remove(_key);
  }

  List<Map<String, dynamic>> _loadRaw() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
  }
}
