import 'package:custom_core_types/custom_core_types.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/presentation/view_state/v_task/task_list_view_state.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';
import 'package:three_tasks/presentation/view_state_updater/tasks_view_state_updater/tasks_view_state_updater.dart';
import 'package:three_tasks/use_case/output_boundary/daily_tasks_presenter.dart';
import 'package:three_tasks/use_case/output_data/o_task/o_task.dart';
import 'package:three_tasks/use_case/output_data/o_task/output_task_list.dart';
import 'package:three_tasks/use_case/output_data/tasks_output_data/tasks_output_data.dart';

/// データ更新反映ポートの具象クラス
class DailyTasksPresenterImpl
    with NotificationFromViewModel
    implements DailyTasksPresenter {
  // todo コンストラクタ
  DailyTasksPresenterImpl({
    required DailyTasksViewStateUpdater viewStateUpdater,
    required NotificationService notificationService,
  })  : _viewStateUpdater = viewStateUpdater,
        notificationService = notificationService;

  /// 日単位タスク ViewState の更新呼び出し口
  final DailyTasksViewStateUpdater _viewStateUpdater;

  /// 通知機能の呼び出し口
  @override
  final NotificationService notificationService;
  /// 更新反映フローを実装
  @override
  Future<void> present(
    DailyTaskOutputData newDataMap,
  )
  // 折りたたみ用
  async {
    try {
      // VTask に変換する
      final Map<Date, TaskListViewStateSnapshot<VDailyTask>> resultMap = newDataMap.unfreeze().map(
            (key, outputTaskList) => MapEntry(
              key,
              _convertToVList(outputTaskList).pass(),
            ),
          );
      _viewStateUpdater.update(resultMap);
    } catch (e, st) {
      notifyError(content: "[DailyTasksPresenter] $e\n$st");
    }
  }

  /// データの型をエンティティから View State へ変換するプライベートメソッド
  TaskListViewState<VDailyTask> _convertToVList(
    OutputTaskList<ODailyTask> outputTaskList,
  ) => outputTaskList.toTaskListViewState();
}
