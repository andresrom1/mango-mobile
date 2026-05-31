// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conductors_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$conductorsControllerHash() =>
    r'e2c8be440c0fe6b616ee4eea98da53b29d07acc5';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$ConductorsController
    extends BuildlessAutoDisposeAsyncNotifier<List<Conductor>> {
  late final int polizaId;

  FutureOr<List<Conductor>> build(int polizaId);
}

/// Gestión de conductores con acceso a un vehículo propio (lado titular).
///
/// Family por `polizaId`: cada pantalla de "Personas con acceso" maneja la
/// lista de su vehículo. Las acciones devuelven `null` si salió bien, o un
/// mensaje en voz de marca para snackbar.
///
/// Copied from [ConductorsController].
@ProviderFor(ConductorsController)
const conductorsControllerProvider = ConductorsControllerFamily();

/// Gestión de conductores con acceso a un vehículo propio (lado titular).
///
/// Family por `polizaId`: cada pantalla de "Personas con acceso" maneja la
/// lista de su vehículo. Las acciones devuelven `null` si salió bien, o un
/// mensaje en voz de marca para snackbar.
///
/// Copied from [ConductorsController].
class ConductorsControllerFamily extends Family<AsyncValue<List<Conductor>>> {
  /// Gestión de conductores con acceso a un vehículo propio (lado titular).
  ///
  /// Family por `polizaId`: cada pantalla de "Personas con acceso" maneja la
  /// lista de su vehículo. Las acciones devuelven `null` si salió bien, o un
  /// mensaje en voz de marca para snackbar.
  ///
  /// Copied from [ConductorsController].
  const ConductorsControllerFamily();

  /// Gestión de conductores con acceso a un vehículo propio (lado titular).
  ///
  /// Family por `polizaId`: cada pantalla de "Personas con acceso" maneja la
  /// lista de su vehículo. Las acciones devuelven `null` si salió bien, o un
  /// mensaje en voz de marca para snackbar.
  ///
  /// Copied from [ConductorsController].
  ConductorsControllerProvider call(int polizaId) {
    return ConductorsControllerProvider(polizaId);
  }

  @override
  ConductorsControllerProvider getProviderOverride(
    covariant ConductorsControllerProvider provider,
  ) {
    return call(provider.polizaId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'conductorsControllerProvider';
}

/// Gestión de conductores con acceso a un vehículo propio (lado titular).
///
/// Family por `polizaId`: cada pantalla de "Personas con acceso" maneja la
/// lista de su vehículo. Las acciones devuelven `null` si salió bien, o un
/// mensaje en voz de marca para snackbar.
///
/// Copied from [ConductorsController].
class ConductorsControllerProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          ConductorsController,
          List<Conductor>
        > {
  /// Gestión de conductores con acceso a un vehículo propio (lado titular).
  ///
  /// Family por `polizaId`: cada pantalla de "Personas con acceso" maneja la
  /// lista de su vehículo. Las acciones devuelven `null` si salió bien, o un
  /// mensaje en voz de marca para snackbar.
  ///
  /// Copied from [ConductorsController].
  ConductorsControllerProvider(int polizaId)
    : this._internal(
        () => ConductorsController()..polizaId = polizaId,
        from: conductorsControllerProvider,
        name: r'conductorsControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$conductorsControllerHash,
        dependencies: ConductorsControllerFamily._dependencies,
        allTransitiveDependencies:
            ConductorsControllerFamily._allTransitiveDependencies,
        polizaId: polizaId,
      );

  ConductorsControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.polizaId,
  }) : super.internal();

  final int polizaId;

  @override
  FutureOr<List<Conductor>> runNotifierBuild(
    covariant ConductorsController notifier,
  ) {
    return notifier.build(polizaId);
  }

  @override
  Override overrideWith(ConductorsController Function() create) {
    return ProviderOverride(
      origin: this,
      override: ConductorsControllerProvider._internal(
        () => create()..polizaId = polizaId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        polizaId: polizaId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<ConductorsController, List<Conductor>>
  createElement() {
    return _ConductorsControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ConductorsControllerProvider && other.polizaId == polizaId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, polizaId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ConductorsControllerRef
    on AutoDisposeAsyncNotifierProviderRef<List<Conductor>> {
  /// The parameter `polizaId` of this provider.
  int get polizaId;
}

class _ConductorsControllerProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          ConductorsController,
          List<Conductor>
        >
    with ConductorsControllerRef {
  _ConductorsControllerProviderElement(super.provider);

  @override
  int get polizaId => (origin as ConductorsControllerProvider).polizaId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
