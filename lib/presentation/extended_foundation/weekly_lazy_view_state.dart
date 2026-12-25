

import 'package:custom_core_types/custom_core_types.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/presentation/view_state/v_task/task_list_view_state.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';

/// データを `Map<UniqueWeek, LazyViewState<WeeklyTaskList<VWeeklyTask>>>` で持ち、
/// 大括弧で [Date] を指定すると、 `LazyViewState<TaskList<VWeeklyTask>>`
/// を返すハッシュマップクラス
///
/// ```
/// final LazyViewState<TaskList<VWeeklyTask>> weeklyTasksState =
///     ref.watch(weeklyTasksViewStateProvider.select((state)=> state[today]));
/// ```
class WeeklyLazyViewState extends AlterKeyLazyMapViewState<UniqueWeek, Date,
    TaskListViewState<VWeeklyTask>> {
  WeeklyLazyViewState({
    required super.onAnyAccess,
    required super.onNewAccess,
    required super.placeholder,
  }) : super(onReference: applyUniqueWeek);

  /// 中括弧で [Date] を指定し、それに対応する [UniqueWeek] key を渡す
  static UniqueWeek? applyUniqueWeek(
      Date date,
      Iterable<UniqueWeek> heldUniqueWeeks,
      )
  // 折りたたみ用
  {
    final matches = heldUniqueWeeks
        .where((week) => week.includesDate(date))
        .toList();

    if (matches.length > 1) {
      throw StateError(
        "複数の UniqueWeek が同じ Date に該当しました。\n"
            "Date: ${date.toStrFormat()}\n"
            "Matched UniqueWeeks: ${matches.join(", ")}",
      );
    }

    return matches.firstOrNull;
  }
}