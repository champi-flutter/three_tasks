// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_tasks_view_state_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DailyTasksViewStateNotifier)
const dailyTasksViewStateProvider = DailyTasksViewStateNotifierProvider._();

final class DailyTasksViewStateNotifierProvider extends $NotifierProvider<
    DailyTasksViewStateNotifier,
    LazyMapViewState<Date, TaskListViewState<VDailyTask>>> {
  const DailyTasksViewStateNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'dailyTasksViewStateProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$dailyTasksViewStateNotifierHash();

  @$internal
  @override
  DailyTasksViewStateNotifier create() => DailyTasksViewStateNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
      LazyMapViewState<Date, TaskListViewState<VDailyTask>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<
          LazyMapViewState<Date, TaskListViewState<VDailyTask>>>(value),
    );
  }
}

String _$dailyTasksViewStateNotifierHash() =>
    r'525b9fc740455fc3140bfe375c72e106292576b4';

abstract class _$DailyTasksViewStateNotifier
    extends $Notifier<LazyMapViewState<Date, TaskListViewState<VDailyTask>>> {
  LazyMapViewState<Date, TaskListViewState<VDailyTask>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<
        LazyMapViewState<Date, TaskListViewState<VDailyTask>>,
        LazyMapViewState<Date, TaskListViewState<VDailyTask>>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<LazyMapViewState<Date, TaskListViewState<VDailyTask>>,
            LazyMapViewState<Date, TaskListViewState<VDailyTask>>>,
        LazyMapViewState<Date, TaskListViewState<VDailyTask>>,
        Object?,
        Object?>;
    element.handleValue(ref, created);
  }
}
