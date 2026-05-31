// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'emergency_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$emergencyControllerHash() =>
    r'3b574a6276f08ec5d8ba56217faf8e92f814aa19';

/// Orquesta "Necesito Ayuda" (spec v2 §4.3): CRUD de contactos + los 4 estados.
///
/// Los métodos de acción devuelven `null` si salió todo bien, o un mensaje de
/// error en voz de marca para mostrar como snackbar. El estado (contactos +
/// tracking activo) se mantiene como fuente de verdad en el provider.
///
/// Copied from [EmergencyController].
@ProviderFor(EmergencyController)
final emergencyControllerProvider =
    AsyncNotifierProvider<EmergencyController, EmergencyData>.internal(
      EmergencyController.new,
      name: r'emergencyControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$emergencyControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$EmergencyController = AsyncNotifier<EmergencyData>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
