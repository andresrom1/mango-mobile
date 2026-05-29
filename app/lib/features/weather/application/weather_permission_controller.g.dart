// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_permission_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$weatherPermissionControllerHash() =>
    r'b7efec527e08a8b95cc36724b5546ddefa627ebc';

/// Lee y solicita el permiso de ubicación necesario para las alertas meteo.
///
/// Copied from [WeatherPermissionController].
@ProviderFor(WeatherPermissionController)
final weatherPermissionControllerProvider =
    AsyncNotifierProvider<
      WeatherPermissionController,
      WeatherLocationStatus
    >.internal(
      WeatherPermissionController.new,
      name: r'weatherPermissionControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$weatherPermissionControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$WeatherPermissionController = AsyncNotifier<WeatherLocationStatus>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
