import 'package:custom_core_types/custom_core_types.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/data_foundation/value_object/task_recurrence.dart';
import 'package:three_tasks/presentation/controller/dto/converter/v_to_i_task.dart';
import 'package:three_tasks/presentation/view_state/v_task/task_list_view_state.dart';
import 'package:three_tasks/use_case/input_data/i_task/input_task_list.dart';
import 'package:three_tasks/use_case/input_data/task_input_data/converter/task_input_converter.dart';
import 'package:three_tasks/presentation/controller/dto/task_control_parameter/task_control_parameter.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';
import 'package:three_tasks/use_case/input_boundary/save_task_changes/draft/discard_draft_use_case.dart';
import 'package:three_tasks/use_case/input_boundary/save_task_changes/draft/draft_task_changes_use_case.dart';
import 'package:three_tasks/use_case/input_boundary/save_task_changes/save_task_changes_use_case.dart';
import 'package:three_tasks/use_case/input_boundary/save_task_changes/save_weekly_task_changes_use_case.dart';
import 'package:three_tasks/use_case/input_data/i_task/i_task.dart';
import 'package:three_tasks/use_case/input_data/task_input_data/task_input_data.dart';

class TasksController {
  TasksController({
    required SaveTaskChangesUseCase saveTaskChangesUseCase,
    required SaveWeeklyTaskChangesUseCase saveWeeklyTaskChangesUseCase,
    required DraftTaskChangesUseCase draftTaskChangesUseCase,
    required DiscardDraftUseCase discardDraftUseCase,
    required EditController editController,
  })  : _discardDraftUseCase = discardDraftUseCase,
        _draftTaskChangesUseCase = draftTaskChangesUseCase,
        _saveTaskChangesUseCase = saveTaskChangesUseCase,
        _saveWeeklyTaskChangesUseCase = saveWeeklyTaskChangesUseCase,
        _editController = editController;

  /// タスク変更保存フローへのアクセス
  final SaveTaskChangesUseCase _saveTaskChangesUseCase;

  /// タスク変更保存フローへのアクセス
  final SaveWeeklyTaskChangesUseCase _saveWeeklyTaskChangesUseCase;

  /// タスク下書きフローへのアクセス
  final DraftTaskChangesUseCase _draftTaskChangesUseCase;

  /// 下書き破棄フローへのアクセス
  final DiscardDraftUseCase _discardDraftUseCase;

  /// 編集状態変更の呼び出し口
  final EditController _editController;

  /// タスク操作時のコールバック
  Future<void> controlTask({
    required bool willAutoSave,
    required TaskList<VTask> currentState,
    required int position,
    String? newTitle,
    bool? newChecked,
    int? newLabelId,
  })
      // 折りたたみ用
      =>
      willAutoSave
          ? _saveAt(
              position,
              state: taskState,
              parameter: parameter,
            )
          : _draftAt(
              position,
              state: taskState,
              parameter: parameter,
            );

  /// [TaskList] 中の指定 [position] のタスクの変更を保存する
  Future<void> _saveAt({
    required int position,
    required TaskListViewStateSnapshot currentState,
    String? newTitle,
    bool? newChecked,
    int? newLabelId,
  })
  // 折りたたみ用
  async {
    // 編集未保存フラグをおろす
    _editController.notifySaved();

    final InputTaskList currentITaskList = switch (currentState.data) {
      TaskListViewState<VDailyTask> daily => daily.toInputTaskList(),
      TaskListViewState<VWeeklyTask> weekly => weekly.toInputTaskList(),
      TaskListViewState<VMonthlyTask> monthly => monthly.toInputTaskList(),
      TaskListViewState<VYearlyTask> yearly => yearly.toInputTaskList(),
      _ => throw StateError("[TasksController._saveAt] View State の型が不正です"),
    };

    // SaveTaskChangesUseCase を起動する
    await _saveTaskChangesUseCase.execute(
      taskInputData: TaskInputData(
        current: currentITaskList.pass(),
        position: position,
        newTitle: newTitle,
        newChecked: newChecked,
        newLabelId: newLabelId,
      ),
    );
  }

  /// [TaskList] 中の指定 [position] のタスクの変更を下書きとして保留する
  Future<void> _draftAt({
    required int position,
    required TaskListViewStateSnapshot currentState,
    String? newTitle,
    bool? newChecked,
    int? newLabelId,
  })
  // 折りたたみ用
  async {
    // 編集未保存フラグを立てる
    _editController.notifyEdited();
    // state をInputData に変換する
    final InputTaskList<ITask> newDraft = currentState.data.toInputTaskList();

    // DraftTaskChangesUseCase を起動する
    await _draftTaskChangesUseCase.execute(
      draftInputData: TaskInputData(
        current: newDraft.pass(),
        position: position,
        newTitle: newTitle,
        newChecked: newChecked,
        newLabelId: newLabelId,
      ),
    );
  }

  /// 現時点でのタスクの View State でタスク変更保存フローを呼び出す
  Future<void> saveCurrent({
    required TaskList<VTask> taskState,
  })
  // 折りたたみ用
  async {
    // 編集未保存フラグをおろす
    _editController.notifySaved();

    // 週タスクの場合
    if (taskState.rec == TaskRec.week) {
      // 空のパラメータを当てはめて、そのまま InputData の固定長リストに変換する
      final TaskList<IWeeklyTask> updatingITaskList = taskState
          .mapValues<IWeeklyTask>(
            (vTask) => TaskInputConverter.toIWeeklyTaskWithoutChange(
              vTask: vTask as VWeeklyTask,
            ),
          )
          .toListAs(TaskList<IWeeklyTask>.fromIterable);

      await _saveWeeklyTaskChangesUseCase.execute(
        taskListInputData: WeeklyTaskInputData(updatingITaskList),
      );
    }
    // 週タスク以外の場合
    else {
      // 空のパラメータを当てはめて、そのまま InputData の固定長リストに変換する
      final TaskList<ITask> updatingITaskList = taskState
          .mapValues<ITask>(
            (vTask) => TaskInputConverter.toITaskWithoutChange(
              vTask: vTask,
            ),
          )
          .toListAs(TaskList<ITask>.fromIterable);

      await _saveTaskChangesUseCase.execute(
        taskListInputData: TaskInputData(updatingITaskList),
      );
    }
  }

  /// 下書きを破棄する
  Future<void> discardDraft({required TaskRec taskRec}) async {
    // 編集未保存フラグをおろす
    _editController.notifyDiscarded();
    await _discardDraftUseCase.execute(taskRec: taskRec);
  }
}
