import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/weather_prefs_store.dart';
import '../domain/acp_payload.dart';

part 'weather_prefs_controller.g.dart';

/// Estado de los switches de severidad de la pestaña Alertas.
///
/// Lee/escribe en [WeatherPrefsStore] (SharedPreferences) — el mismo backend
/// que consulta el isolate de background al decidir si notificar. Default:
/// Severe + Extreme prendidos.
@Riverpod(keepAlive: true)
class WeatherPrefsController extends _$WeatherPrefsController {
  WeatherPrefsStore? _store;

  @override
  Future<Map<AcpSeverity, bool>> build() async {
    final store = await WeatherPrefsStore.open();
    _store = store;
    return store.all();
  }

  /// Prende/apaga una severidad y refresca el estado.
  Future<void> toggle(AcpSeverity severity, {required bool enabled}) async {
    final store = _store;
    if (store == null) return;
    await store.setEnabled(severity, enabled);
    state = AsyncData(store.all());
  }
}
