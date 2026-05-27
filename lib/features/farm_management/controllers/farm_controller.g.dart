// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'farm_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(consultantFarmsStream)
final consultantFarmsStreamProvider = ConsultantFarmsStreamProvider._();

final class ConsultantFarmsStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FarmModel>>,
          List<FarmModel>,
          Stream<List<FarmModel>>
        >
    with $FutureModifier<List<FarmModel>>, $StreamProvider<List<FarmModel>> {
  ConsultantFarmsStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'consultantFarmsStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$consultantFarmsStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<FarmModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<FarmModel>> create(Ref ref) {
    return consultantFarmsStream(ref);
  }
}

String _$consultantFarmsStreamHash() =>
    r'b36c41569d33c8a1fd13789c24e1f3dec5313e63';

@ProviderFor(farmerFarmsStream)
final farmerFarmsStreamProvider = FarmerFarmsStreamProvider._();

final class FarmerFarmsStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FarmModel>>,
          List<FarmModel>,
          Stream<List<FarmModel>>
        >
    with $FutureModifier<List<FarmModel>>, $StreamProvider<List<FarmModel>> {
  FarmerFarmsStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'farmerFarmsStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$farmerFarmsStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<FarmModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<FarmModel>> create(Ref ref) {
    return farmerFarmsStream(ref);
  }
}

String _$farmerFarmsStreamHash() => r'a6b3c6fbd1cb66979aad47676dcbeca8b6d52488';

@ProviderFor(FarmController)
final farmControllerProvider = FarmControllerProvider._();

final class FarmControllerProvider
    extends $AsyncNotifierProvider<FarmController, void> {
  FarmControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'farmControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$farmControllerHash();

  @$internal
  @override
  FarmController create() => FarmController();
}

String _$farmControllerHash() => r'57f64b6902739b3d1a82d3e2cc9272336593ddbe';

abstract class _$FarmController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
