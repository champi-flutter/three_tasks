import 'package:custom_core_types/custom_core_types.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:three_tasks/di/use_case_providers/use_case_providers.dart';
import 'package:three_tasks/presentation/extended_foundation/weekly_lazy_map.dart';
import 'package:three_tasks/presentation/extended_foundation/weekly_lazy_view_state.dart';
import 'package:three_tasks/presentation/view_state/v_task/task_list_view_state.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';
import 'package:three_tasks/presentation/view_state_updater/tasks_view_state_updater/tasks_view_state_updater.dart';
import 'package:three_tasks/use_case/input_boundary/notify_access/notify_tasks_access_use_case.dart';
import 'package:three_tasks/use_case/input_boundary/watch_tasks/watch_weekly_tasks_use_case.dart';
import 'package:three_tasks/use_case/input_data/task_input_data/notify_tasks_access/notify_tasks_access_input_data.dart';

part 'weekly_tasks_view_state_notifier.g.dart';

@riverpod
class WeeklyTasksViewStateNotifier extends _$WeeklyTasksViewStateNotifier
    implements WeeklyTasksViewStateUpdater {
  // todo 初期化
  @override
  WeeklyLazyViewState build() {
    // ハンドラ（`_handleDayTasksUpdating`）が1回起動して初めて実際のデータが表示される
    return WeeklyLazyViewState(
      onAnyAccess: _onAccess,
      onNewAccess: _startWatching,
      placeholder: _placeholder,
    );
  }

  /// リスト要素数 0 （データ未受信）時の仮データ（ID: -1 ）
  TaskListViewState<VWeeklyTask> _placeholder(Date targetDate) =>
      TaskListViewState<VWeeklyTask>.placeholder(
          VWeeklyTask.placeholder(targetDate),
      );

  // todo 依存先
  /// タスク監視フローへのアクセス
  WatchWeeklyTasksUseCase get _watchWeeklyTasksUseCase =>
      ref.read(watchWeeklyTasksUseCaseProvider);

  /// アクセス通知フローへのアクセス
  NotifyWeeklyTasksAccessUseCase get _notifyWeeklyTasksAccessUseCase =>
      ref.read(notifyWeeklyTasksAccessUseCaseProvider);

  /// アクセスを通知する
  void _onAccess(UniqueWeek week) => _notifyWeeklyTasksAccessUseCase.execute(
        NotifyWeeklyTasksAccessInputData(week: week),
      );

  /// 監視フローを開始する
  ///
  /// fixme 対象日付に対して複数の [UniqueWeek] ができるのは、
  ///  1. 新しい週タスクを作成
  ///  2. 週の開始日を変更
  ///  3. もともとの週の開始日〜変更後の開始日までの日付からタスクがなくなる
  ///  4. 履歴でそれらの日付の週タスクを参照すると、「新たな週」判定になる
  ///  5. それによってできた週タスクの期間の一部が他の週タスクとかぶる
  ///
  /// というプロセスで発生するため、要修正。（2026/12/25）
  void _startWatching(Date targetDate) {
    // 未来の日付なら何もしない
    if (targetDate > today) {
      return;
    }
    _watchWeeklyTasksUseCase.initAt(targetDate);
  }

  /// View State 更新メソッド
  @override
  void update(Map<UniqueWeek, WeeklyTaskList<VWeeklyTask>> newData) {
    final Map<UniqueWeek, LazyViewState<WeeklyTaskList<VWeeklyTask>>>
        newStateMap = {};
    // リビルドを行うトリガー
    bool isChanged = false;
    // 各エントリ（週とタスクリスト）
    for (final newEntry in newData.entries) {
      final UniqueWeek updatedWeek = newEntry.key;
      final WeeklyTaskList<VWeeklyTask> newTaskList = newEntry.value;
      // 中身が違うのを確認したら、リビルドトリガーをオンにする
      if (!newTaskList.isUnorderedEqualTo(state[updatedWeek])) {
        isChanged = true;
      }
      newStateMap[updatedWeek] = LazyViewState.data(newTaskList);
    }
    if (isChanged) {
      // state を更新して、リビルドを促す
      state = state.copyAs(newStateMap);
    }
  }

  /// 現時点での [date] を含む週タスクの [state]
  TaskListViewState<VWeeklyTask> getCurrentStateAt(Date date) => state[date].data;
}

/// todo printメソッド [週タスクVM]
void _print(String s1, [String? s2, String? s3, String? s4, String? s5]) {
  if (kDebugMode) {
    print("");
    print("[週タスクVM]　" + s1);
    if (s2 != null) print("[週タスクVM]　" + s2);
    if (s3 != null) print("[週タスクVM]　" + s3);
    if (s4 != null) print("[週タスクVM]　" + s4);
    if (s5 != null) print("[週タスクVM]　" + s5);
    print("");
  }
}
