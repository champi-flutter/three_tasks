import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:three_tasks/presentation/view_state_notifier/daily_tasks_view_state_notifier/daily_tasks_view_state_notifier.dart';
import 'package:three_tasks/presentation/view_state_updater/tasks_view_state_updater/tasks_view_state_updater.dart';

part 'notifier_providers.g.dart';

@riverpod
DailyTasksViewStateUpdater dailyTasksViewStateUpdater(Ref ref) => ref.watch(
      dailyTasksViewStateProvider.notifier,
    );

@riverpod
WeeklyTasksViewStateUpdater weeklyTasksViewStateUpdater(Ref ref) => ref.watch(
  weeklyTasksViewStateProvider.notifier,
);

@riverpod
MonthlyTasksViewStateUpdater monthlyTasksViewStateUpdater(Ref ref) => ref.watch(
  monthlyTasksViewStateProvider.notifier,
);

@riverpod
YearlyTasksViewStateUpdater yearlyTasksViewStateUpdater(Ref ref) => ref.watch(
  yearlyTasksViewStateProvider.notifier,
);

@riverpod
LabelsStateNotifier labelsStateNotifier(Ref ref) => LabelsStateHandler();

@riverpod
PageSettingsStateNotifier pageSettingsStateNotifier(Ref ref) =>
    PageSettingsStateHandler();
