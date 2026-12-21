import 'package:custom_core_types/custom_core_types.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/presentation/view_state/v_task/converter/to_v_task.dart';
import 'package:three_tasks/presentation/view_state/v_task/task_list_view_state.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';
import 'package:three_tasks/presentation/view_state_updater/tasks_view_state_updater/tasks_view_state_updater.dart';
import 'package:three_tasks/use_case/output_boundary/monthly_tasks_presenter.dart';
import 'package:three_tasks/use_case/output_data/o_task/o_task.dart';
import 'package:three_tasks/use_case/output_data/o_task/output_task_list.dart';
import 'package:three_tasks/use_case/output_data/tasks_output_data/tasks_output_data.dart';

/// データ更新反映ポートの具象クラス
class MonthlyTasksPresenterImpl
    with NotificationFromViewModel
    implements MonthlyTasksPresenter {
  // todo コンストラクタ
  MonthlyTasksPresenterImpl({
    required MonthlyTasksViewStateUpdater viewStateUpdater,
    required NotificationService notificationService,
  })  : _viewStateUpdater = viewStateUpdater,
        notificationService = notificationService;

  /// 月単位タスク ViewState の更新呼び出し口
  final MonthlyTasksViewStateUpdater _viewStateUpdater;

  /// 通知機能の呼び出し口
  @override
  final NotificationService notificationService;
  /// 更新反映フローを実装
  @override
  Future<void> present(MonthlyTaskOutputData newDataMap) async {
    // VTask に変換する
    final Map<Month, TaskListViewStateSnapshot<VMonthlyTask>> resultMap = newDataMap.unfreeze().map(
          (key, outputTaskList) => MapEntry(
        key,
        _convertToVList(outputTaskList).pass(),
      ),
    );
    _viewStateUpdater.update(resultMap);
  }

  /// データの型をエンティティから View State へ変換するプライベートメソッド
  TaskListViewState<VMonthlyTask> _convertToVList(
    OutputTaskList<OMonthlyTask> outputTaskList,
  ) => outputTaskList.toTaskListViewState();
}
