import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/polizas_repository.dart';
import '../domain/home_bundle.dart';

part 'home_controller.g.dart';

/// Estado de la Home: pólizas + PAS + compartidos.
///
/// Estrategia: si hay cache, lo entregamos inmediato (loading-less) y
/// disparamos un refresh silencioso en paralelo. Si no, esperamos red.
/// `refresh()` se invoca por pull-to-refresh y por on-foreground.
@Riverpod(keepAlive: true)
class HomeController extends _$HomeController {
  @override
  Future<HomeBundle> build() async {
    final repo = ref.watch(polizasRepositoryProvider);

    final cached = await repo.readCache();
    if (cached != null) {
      // Servimos cache + actualizamos sin bloquear al usuario.
      unawaited(_silentRefresh(repo));
      return cached;
    }
    return repo.fetchFresh();
  }

  Future<void> _silentRefresh(PolizasRepository repo) async {
    try {
      final fresh = await repo.fetchFresh();
      state = AsyncData(fresh);
    } catch (_) {
      // Sin red: dejamos el cache como está, sin romper la UI.
    }
  }

  /// Fuerza un fetch a red y actualiza el estado. Pull-to-refresh + lifecycle.
  Future<void> refresh() async {
    final repo = ref.read(polizasRepositoryProvider);
    state = const AsyncLoading<HomeBundle>().copyWithPrevious(state);
    state = await AsyncValue.guard(repo.fetchFresh);
  }
}
