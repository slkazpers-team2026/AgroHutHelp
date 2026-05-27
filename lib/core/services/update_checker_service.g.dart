// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_checker_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(updateCheckerService)
final updateCheckerServiceProvider = UpdateCheckerServiceProvider._();

final class UpdateCheckerServiceProvider
    extends
        $FunctionalProvider<
          UpdateCheckerService,
          UpdateCheckerService,
          UpdateCheckerService
        >
    with $Provider<UpdateCheckerService> {
  UpdateCheckerServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateCheckerServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateCheckerServiceHash();

  @$internal
  @override
  $ProviderElement<UpdateCheckerService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UpdateCheckerService create(Ref ref) {
    return updateCheckerService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateCheckerService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateCheckerService>(value),
    );
  }
}

String _$updateCheckerServiceHash() =>
    r'6e3684368ae402fc653675643231bf86a718f80e';
