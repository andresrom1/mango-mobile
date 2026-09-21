// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'claim_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$claimControllerHash() => r'132dd97752b97ac2980652d22fc6f08d4c723db6';

/// Controla el flujo de "Tuve un Siniestro" (spec v2 §4.2).
///
/// Estado A → submitting → Estado B (lock 48hs) → Estado A automático al
/// expirar.
///
/// Sin PAS: hay dos casos distintos.
///  - **Proactivo** (build): si el Home no conoce ningún PAS, arrancamos en
///    Estado "sin PAS" con el copy de marca y sin slider; el 911 sigue visible.
///  - **Al avisar** (submit): si el Home conocía un PAS (Estado A con botón de
///    llamada) pero el backend responde 422 `NO_PAS_ASSIGNED`, NO mutamos en
///    silencio: nos quedamos en Estado A, mostramos el error y conservamos el
///    botón "Llamar a {PAS}". Nunca fallar en silencio (regla del repo).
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
