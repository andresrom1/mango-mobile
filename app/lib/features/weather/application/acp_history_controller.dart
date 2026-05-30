import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/acp_history_store.dart';
import 'weather_messaging.dart';

part 'acp_history_controller.g.dart';

/// Expone el historial local de avisos disparados para la pestaña Alertas.
///
/// Relee de disco en cada build (`openFresh`) porque el historial lo escribe el
/// isolate de background de FCM, no la UI. La pantalla invalida este provider al
/// volver a foco para reflejar avisos llegados con la app en segundo plano.
@riverpod
class AcpHistoryController extends _$AcpHistoryController {
  @override
  Future<List<AcpHistoryEntry>> build() async {
    // Refrescar al instante cuando un aviso dispara en foreground.
    void onProcessed() => ref.invalidateSelf();
    acpProcessedNotifier.addListener(onProcessed);
    ref.onDispose(() => acpProcessedNotifier.removeListener(onProcessed));

    final store = await AcpHistoryStore.openFresh();
    return store.all();
  }

  /// Fuerza una relectura (al volver a la pestaña / resume de la app).
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final store = await AcpHistoryStore.openFresh();
      return store.all();
    });
  }

  /// Borra todo el historial local y deja la lista vacía.
  Future<void> clear() async {
    final store = await AcpHistoryStore.openFresh();
    await store.clear();
    state = const AsyncData([]);
  }
}
