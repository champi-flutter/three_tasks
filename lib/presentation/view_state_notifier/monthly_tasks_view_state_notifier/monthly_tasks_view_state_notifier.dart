import 'package:custom_core_types/custom_core_types.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/di/use_case_providers/use_case_providers.dart';
import 'package:three_tasks/presentation/presenter/monthly_tasks_presenter_impl.dart';
import 'package:three_tasks/presentation/view_state/v_task/task_list_view_state.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:three_tasks/presentation/view_state_updater/tasks_view_state_updater/tasks_view_state_updater.dart';
import 'package:three_tasks/use_case/input_boundary/notify_access/notify_tasks_access_use_case.dart';
import 'package:three_tasks/use_case/input_boundary/watch_tasks/watch_monthly_tasks_use_case.dart';
import 'package:three_tasks/use_case/input_data/task_input_data/notify_tasks_access/notify_tasks_access_input_data.dart';

part 'monthly_tasks_view_state_notifier.g.dart';

/// 月単位タスク View Model
@riverpod
class MonthlyTasksViewStateNotifier extends _$MonthlyTasksViewStateNotifier
    implements MonthlyTasksViewStateUpdater {
  // todo 初期化
  @override
  LazyMapViewState<Month, TaskListViewState<VMonthlyTask>> build() {
    // リスト要素数 0 （データ未受信）時の仮データ（ID: -1 ）
    // ハンドラ（`_handleDayTasksUpdating`）が1回起動して初めて実際のデータが表示される
    return LazyMapViewState(
      onAnyAccess: _onAccess,
      onNewAccess: _startWatching,
      placeholder: _placeholder,
    );
  }

  /// リスト要素数 0 （データ未受信）時の仮データ（ID: -1 ）
  TaskListViewState<VMonthlyTask> _placeholder(Month targetMonth) =>
      TaskListViewState<VMonthlyTask>.placeholder(
        VMonthlyTask.placeholder(),
      );

  // todo 依存先
  /// タスク監視フローへのアクセス
  WatchMonthlyTasksUseCase get _watchMonthlyTasksUseCase =>
      ref.read(watchMonthlyTasksUseCaseProvider);

  /// アクセス通知フローへのアクセス
  NotifyMonthlyTasksAccessUseCase get _notifyMonthlyTasksAccessUseCase =>
      ref.read(notifyMonthlyTasksAccessUseCaseProvider);

  /// アクセスを通知する
  void _onAccess(Month month) => _notifyMonthlyTasksAccessUseCase.execute(
        NotifyMonthlyTasksAccessInputData(month: month),
      );

  /// 監視フローを開始する
  void _startWatching(Month targetMonth) {
    // 未来の日付なら何もしない
    if (targetMonth > thisMonth) {
      return;
    }
    _watchMonthlyTasksUseCase.initAt(targetMonth);
  }

  /// View State 更新メソッド
  ///
  /// キャッシュは追加されるたびに、LFU 方式で evict される。
  @override
  void update(Map<Month, TaskListViewStateSnapshot<VMonthlyTask>> newData) {
    final Map<Month, LazyViewState<TaskListViewState<VMonthlyTask>>> newStateMap = {};
    // リビルドを行うトリガー
    bool isChanged = false;
    // 各エントリ（月とタスクリスト）
    for (final newEntry in newData.entries) {
      final Month targetMonth = newEntry.key;
      final TaskListViewState<VMonthlyTask> newTaskList = newEntry.value.data;
      // 中身が違うのを確認したら、リビルドトリガーをオンにする
      if (!newTaskList.isUnorderedEqualTo(state[targetMonth])) {
        isChanged = true;
      }
      newStateMap[targetMonth] = LazyViewState.data(newTaskList);
    }
    if (isChanged) {
      // state を更新してリビルドを促す
      state = state.copyAs(newStateMap);
    }
  }

  TaskListViewState<VMonthlyTask> getCurrentStateAt(Month month) => state[month].data;
}

/// printメソッド [月タスクVM]
void _print(String s1, [String? s2, String? s3, String? s4, String? s5]) {
  if (kDebugMode) {
    print("");
    print("[月タスクVM]　" + s1);
    if (s2 != null) print("[月タスクVM]　" + s2);
    if (s3 != null) print("[月タスクVM]　" + s3);
    if (s4 != null) print("[月タスクVM]　" + s4);
    if (s5 != null) print("[月タスクVM]　" + s5);
    print("");
  }
}
