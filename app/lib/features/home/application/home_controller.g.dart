// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$homeControllerHash() => r'ecf0944c31ff08e41ad822ba255f25fa6a9f1dd3';

/// Estado de la Home: pólizas + PAS + compartidos.
///
/// Estrategia: si hay cache, lo entregamos inmediato (loading-less) y
/// disparamos un refresh silencioso en paralelo. Si no, esperamos red.
/// `refresh()` se invoca por pull-to-refresh y por on-foreground.
///
/// Copied from [HomeController].
@ProviderFor(HomeController)
final homeControllerProvider =
    AsyncNotifierProvider<HomeController, HomeBundle>.internal(
      HomeController.new,
      name: r'homeControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$homeControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$HomeController = AsyncNotifier<HomeBundle>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
