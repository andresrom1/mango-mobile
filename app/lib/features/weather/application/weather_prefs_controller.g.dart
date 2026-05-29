// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_prefs_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$weatherPrefsControllerHash() =>
    r'4dc4dce9284ad001d1b40685e4367ebc8beaef28';

/// Estado de los switches de severidad de la pestaña Alertas.
///
/// Lee/escribe en [WeatherPrefsStore] (SharedPreferences) — el mismo backend
/// que consulta el isolate de background al decidir si notificar. Default:
/// Severe + Extreme prendidos.
///
/// Copied from [WeatherPrefsController].
@ProviderFor(WeatherPrefsController)
final weatherPrefsControllerProvider =
    AsyncNotifierProvider<
      WeatherPrefsController,
      Map<AcpSeverity, bool>
    >.internal(
      WeatherPrefsController.new,
      name: r'weatherPrefsControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$weatherPrefsControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$WeatherPrefsController = AsyncNotifier<Map<AcpSeverity, bool>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
