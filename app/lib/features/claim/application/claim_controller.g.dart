// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'claim_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$claimControllerHash() => r'fc3e716259353be8de1462c2b47d94df680c2057';

/// Controla el flujo de "Tuve un Siniestro" (spec v2 §4.2).
///
/// Estado A → submitting → Estado B (lock 48hs) → Estado A automático al
/// expirar. Si el backend no resuelve PAS (422 `NO_PAS_ASSIGNED`) o el usuario
/// no tiene PAS en cache, mostramos Estado "sin PAS" con el copy de marca y
/// sin slider; el botón 911 sigue visible en la pantalla.
///
/// Copied from [ClaimController].
@ProviderFor(ClaimController)
final claimControllerProvider =
    AsyncNotifierProvider<ClaimController, ClaimState>.internal(
      ClaimController.new,
      name: r'claimControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$claimControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$ClaimController = AsyncNotifier<ClaimState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
