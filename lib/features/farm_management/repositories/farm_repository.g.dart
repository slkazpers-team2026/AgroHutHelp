// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'farm_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(farmRepository)
final farmRepositoryProvider = FarmRepositoryProvider._();

final class FarmRepositoryProvider
    extends $FunctionalProvider<FarmRepository, FarmRepository, FarmRepository>
    with $Provider<FarmRepository> {
  FarmRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'farmRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$farmRepositoryHash();

  @$internal
  @override
  $ProviderElement<FarmRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FarmRepository create(Ref ref) {
    return farmRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FarmRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FarmRepository>(value),
    );
  }
}

String _$farmRepositoryHash() => r'c1ee6df9c53b34d5bf4393ce074cd47750232055';
