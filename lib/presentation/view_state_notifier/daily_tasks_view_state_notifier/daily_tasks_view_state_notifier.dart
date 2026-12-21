import 'package:custom_core_types/custom_core_types.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/di/use_case_providers/use_case_providers.dart';
import 'package:three_tasks/presentation/view_state/v_task/task_list_view_state.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';
import 'package:three_tasks/presentation/view_state_updater/tasks_view_state_updater/tasks_view_state_updater.dart';
import 'package:three_tasks/use_case/input_boundary/notify_access/notify_tasks_access_use_case.dart';
import 'package:three_tasks/use_case/input_boundary/watch_tasks/watch_daily_tasks_use_case.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:three_tasks/use_case/input_data/task_input_data/notify_tasks_access/notify_tasks_access_input_data.dart';

part 'daily_tasks_view_state_notifier.g.dart';

@riverpod
class DailyTasksViewStateNotifier extends _$DailyTasksViewStateNotifier implements DailyTasksViewStateUpdater{
  // todo 初期化
  @override
  LazyMapViewState<Date, TaskListViewState<VDailyTask>> build() {
    // リスト要素数 0 （データ未受信）時の仮データ（ID: -1 ）
    // ハンドラ（`_handleDayTasksUpdating`）が1回起動して初めて実際のデータが表示される
    return LazyMapViewState(
      onAnyAccess: _onAccess,
      onNewAccess: _startWatching,
      placeholder: _placeholder,
    );
  }

  /// リスト要素数 0 （データ未受信）時の仮データ（ID: -1 ）
  TaskListViewState<VDailyTask> _placeholder(Date targetDate) =>
      TaskListViewState<VDailyTask>.placeholder(
        VDailyTask.placeholder(date: targetDate),
      );

  // todo 依存先
  /// タスク監視フローへのアクセス
  WatchDailyTasksUseCase get _watchDailyTasksUseCase =>
      ref.read(watchDailyTasksUseCaseProvider);

  /// アクセス通知フローへのアクセス
  NotifyDailyTasksAccessUseCase get _notifyDailyTasksAccessUseCase =>
      ref.read(notifyDailyTasksAccessUseCaseProvider);

  /// アクセスを通知する
  void _onAccess(Date date) => _notifyDailyTasksAccessUseCase.execute(
        NotifyDailyTasksAccessInputData(date: date),
      );

  /// 監視フローを開始する
  void _startWatching(Date targetDate) {
    // 未来の日付なら何もしない
    if (targetDate > today) {
      return;
    }
    _watchDailyTasksUseCase.initAt(targetDate);
  }

  /// [state] 更新メソッド
  ///
  /// キャッシュは追加されるたびに、LFU 方式で evict される。
  @override
  void update(Map<Date, TaskListViewStateSnapshot<VDailyTask>> newData) {
    final Map<Date, LazyViewState<TaskListViewState<VDailyTask>>> newStateMap =
        {};
    // リビルドを行うトリガー
    bool isChanged = false;
    // 各エントリ（日付とタスクリスト）
    for (final newEntry in newData.entries) {
      final Date targetDate = newEntry.key;
      final TaskListViewState<VDailyTask> newTaskList = newEntry.value.data;
      // 中身が違うのを確認したら、リビルドトリガーをオンにする
      if (!newTaskList.isUnorderedEqualTo(state[targetDate])) {
        isChanged = true;
      }
      newStateMap[targetDate] = LazyViewState.data(newTaskList);
    }
    if (isChanged) {
      // state を更新してリビルドを促す
      state = state.copyAs(newStateMap);
    }
  }

  TaskListViewState<VDailyTask> getCurrentStateAt(Date date) =>
      state[date].data;
}

/// printメソッド [当日のタスクVM]
void _print(String s1, [String? s2, String? s3, String? s4, String? s5]) {
  if (kDebugMode) {
    print("");
    print("[当日のタスクVM]　" + s1);
    if (s2 != null) print("[当日のタスクVM]　" + s2);
    if (s3 != null) print("[当日のタスクVM]　" + s3);
    if (s4 != null) print("[当日のタスクVM]　" + s4);
    if (s5 != null) print("[当日のタスクVM]　" + s5);
    print("");
  }
}
