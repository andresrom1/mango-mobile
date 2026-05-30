// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'acp_history_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$acpHistoryControllerHash() =>
    r'527877374ca32466bbb48e03e25435b43034e97d';

/// Expone el historial local de avisos disparados para la pestaña Alertas.
///
/// Relee de disco en cada build (`openFresh`) porque el historial lo escribe el
/// isolate de background de FCM, no la UI. La pantalla invalida este provider al
/// volver a foco para reflejar avisos llegados con la app en segundo plano.
///
/// Copied from [AcpHistoryController].
@ProviderFor(AcpHistoryController)
final acpHistoryControllerProvider =
    AutoDisposeAsyncNotifierProvider<
      AcpHistoryController,
      List<AcpHistoryEntry>
    >.internal(
      AcpHistoryController.new,
      name: r'acpHistoryControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$acpHistoryControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$AcpHistoryController =
    AutoDisposeAsyncNotifier<List<AcpHistoryEntry>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
