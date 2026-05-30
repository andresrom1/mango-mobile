// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'documents_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$vehicleSuggestionsHash() =>
    r'ae72815f49aee5f2fd740bbf0acf26af8996b730';

/// Patentes aseguradas del cliente (cache de Home) que todavía no están en
/// Documentación. Atajo para sumar un vehículo sin tipear la patente.
///
/// Copied from [vehicleSuggestions].
@ProviderFor(vehicleSuggestions)
final vehicleSuggestionsProvider =
    AutoDisposeProvider<List<VehicleSuggestion>>.internal(
      vehicleSuggestions,
      name: r'vehicleSuggestionsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$vehicleSuggestionsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef VehicleSuggestionsRef = AutoDisposeProviderRef<List<VehicleSuggestion>>;
String _$documentsControllerHash() =>
    r'ef1cb7f1e39e92ae9982ae37db0b867555bf000c';

/// Estado de Documentación Digital (Fase 5). Arma las secciones (Personal + un
/// bloque por vehículo) a partir de la metadata local. Sin red.
///
/// Copied from [DocumentsController].
@ProviderFor(DocumentsController)
final documentsControllerProvider =
    AsyncNotifierProvider<DocumentsController, DocumentsView>.internal(
      DocumentsController.new,
      name: r'documentsControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$documentsControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$DocumentsController = AsyncNotifier<DocumentsView>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
