// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(templatesStream)
final templatesStreamProvider = TemplatesStreamProvider._();

final class TemplatesStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ScheduleTemplateModel>>,
          List<ScheduleTemplateModel>,
          Stream<List<ScheduleTemplateModel>>
        >
    with
        $FutureModifier<List<ScheduleTemplateModel>>,
        $StreamProvider<List<ScheduleTemplateModel>> {
  TemplatesStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'templatesStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$templatesStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<ScheduleTemplateModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ScheduleTemplateModel>> create(Ref ref) {
    return templatesStream(ref);
  }
}

String _$templatesStreamHash() => r'e70e95ffaa20acdbe17756928e888d09d1b5e373';

@ProviderFor(farmScheduleStream)
final farmScheduleStreamProvider = FarmScheduleStreamFamily._();

final class FarmScheduleStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ScheduleDayModel>>,
          List<ScheduleDayModel>,
          Stream<List<ScheduleDayModel>>
        >
    with
        $FutureModifier<List<ScheduleDayModel>>,
        $StreamProvider<List<ScheduleDayModel>> {
  FarmScheduleStreamProvider._({
    required FarmScheduleStreamFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'farmScheduleStreamProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$farmScheduleStreamHash();

  @override
  String toString() {
    return r'farmScheduleStreamProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ScheduleDayModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ScheduleDayModel>> create(Ref ref) {
    final argument = this.argument as String;
    return farmScheduleStream(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FarmScheduleStreamProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$farmScheduleStreamHash() =>
    r'c53efa55eb8766eaa5c6ec5fe9fd0dbd5dc6834b';

final class FarmScheduleStreamFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ScheduleDayModel>>, String> {
  FarmScheduleStreamFamily._()
    : super(
        retry: null,
        name: r'farmScheduleStreamProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FarmScheduleStreamProvider call(String farmId) =>
      FarmScheduleStreamProvider._(argument: farmId, from: this);

  @override
  String toString() => r'farmScheduleStreamProvider';
}

@ProviderFor(ScheduleController)
final scheduleControllerProvider = ScheduleControllerProvider._();

final class ScheduleControllerProvider
    extends $AsyncNotifierProvider<ScheduleController, void> {
  ScheduleControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scheduleControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scheduleControllerHash();

  @$internal
  @override
  ScheduleController create() => ScheduleController();
}

String _$scheduleControllerHash() =>
    r'4cf5bd84305230afe640ec1fd1c13c85f2180f19';

abstract class _$ScheduleController extends $AsyncNotifier<void> {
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
