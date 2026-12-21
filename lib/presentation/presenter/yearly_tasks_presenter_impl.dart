import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/presentation/view_state/v_task/task_list_view_state.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';
import 'package:three_tasks/presentation/view_state_updater/tasks_view_state_updater/tasks_view_state_updater.dart';
import 'package:three_tasks/use_case/output_boundary/yearly_tasks_presenter.dart';
import 'package:three_tasks/use_case/output_data/o_task/o_task.dart';
import 'package:three_tasks/use_case/output_data/o_task/output_task_list.dart';
import 'package:three_tasks/use_case/output_data/tasks_output_data/tasks_output_data.dart';

/// データ更新反映ポートの具象クラス
class YearlyTasksPresenterImpl
    with NotificationFromViewModel
    implements YearlyTasksPresenter {
  // todo コンストラクタ
  YearlyTasksPresenterImpl({
    required YearlyTasksViewStateUpdater viewStateUpdater,
    required NotificationService notificationService,
  })  : _viewStateUpdater = viewStateUpdater,
        notificationService = notificationService;

  /// 年単位タスク ViewState の更新呼び出し口
  final YearlyTasksViewStateUpdater _viewStateUpdater;

  /// 通知機能の呼び出し口
  @override
  final NotificationService notificationService;

  /// 更新反映フローを実装
  @override
  Future<void> present(YearlyTaskOutputData newDataMap) async {
    // VTask に変換する
    final Map<int, TaskListViewStateSnapshot<VYearlyTask>> resultMap = newDataMap.unfreeze().map(
          (key, outputTaskList) => MapEntry(
        key,
        _convertToVList(outputTaskList).pass(),
      ),
    );
    // ViewModel の update を呼び出す
    _viewStateUpdater.update(resultMap);
  }

  /// データの型をエンティティから View State へ変換するプライベートメソッド
  TaskListViewState<VYearlyTask> _convertToVList(OutputTaskList<OYearlyTask> outputTaskList,
      ) => outputTaskList.toTaskListViewState();
}
