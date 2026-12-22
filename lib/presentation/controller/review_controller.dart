import 'package:custom_core_types/custom_core_types.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/data_foundation/value_object/task_recurrence.dart';
import 'package:three_tasks/presentation/view_state/v_task/task_list_view_state.dart';
import 'package:three_tasks/use_case/input_data/i_task/input_task_list.dart';
import 'package:three_tasks/use_case/input_data/task_input_data/converter/task_input_converter.dart';
import 'package:three_tasks/presentation/controller/dto/review_control_parameter/review_control_parameter.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';
import 'package:three_tasks/use_case/input_boundary/save_task_changes/draft/discard_draft_use_case.dart';
import 'package:three_tasks/use_case/input_boundary/save_task_changes/draft/draft_task_changes_use_case.dart';
import 'package:three_tasks/use_case/input_boundary/save_task_changes/save_task_changes_use_case.dart';
import 'package:three_tasks/use_case/input_boundary/save_task_changes/save_weekly_task_changes_use_case.dart';
import 'package:three_tasks/use_case/input_data/i_task/i_task.dart';
import 'package:three_tasks/use_case/input_data/task_input_data/task_input_data.dart';
import 'package:three_tasks/use_case/input_data/value_object/task_list_position_input.dart';

/// レビュー操作クラス
class ReviewController {
  // todo コンストラクタ
  ReviewController({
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

  /// レビュー操作時のコールバック
  Future<void> controlReview({
    required bool willAutoSave,
    required TaskListViewStateSnapshot<VTask> currentState,
    required int position,
    String? newResult,
    String? newNext,
  })
  // 折りたたみ用
  =>
      willAutoSave
          ? _saveAt(
        position: position,
        currentState: currentState,
        newResult: newResult,
        newNext: newNext,
      )
          : _draftAt(
        position: position,
        currentState: currentState,
        newResult: newResult,
        newNext: newNext,
      );

  /// [TaskListViewState] 中の指定 [position] のレビューの変更を保存する
  Future<void> _saveAt({
    required int position,
    required TaskListViewStateSnapshot currentState,
    String? newResult,
    String? newNext,
  })
  // 折りたたみ用
  async {
    // 編集未保存フラグをおろす
    _editController.notifySaved();

    // ViewState のリストを、InputData に変換する
    final InputTaskList<ITask> currentITaskList =
    currentState.data.toInputTaskList();

    // SaveTaskChangesUseCase を起動する
    await _saveTaskChangesUseCase.execute(
      taskInputData: TaskReviewInputData(
        current: currentITaskList.pass(),
        position: position,
        newResult: newResult,
        newNext: newNext,
      ),
    );
  }

  /// [TaskListViewState] 中の指定 [position] のレビューの変更を下書きとして保留する
  Future<void> _draftAt({
    required int position,
    required TaskListViewStateSnapshot currentState,
    String? newResult,
    String? newNext,
  })
  // 折りたたみ用
  async {
    // 編集未保存フラグを立てる
    _editController.notifyEdited();

    // ViewState のリストを、InputData に変換する
    final InputTaskList<ITask> newDraft = currentState.data.toInputTaskList();

    // DraftTaskChangesUseCase を起動する
    await _draftTaskChangesUseCase.execute(
      draftInputData: TaskReviewInputData(
        current: newDraft.pass(),
        position: position,
        newResult: newResult,
        newNext: newNext,
      ),
    );
  }

  /// 現時点でのタスクの View State でレビュー変更保存フローを呼び出す
  Future<void> saveCurrent({
    required TaskListViewStateSnapshot<VTask> taskState,
  })
  // 折りたたみ用
  async  {
    // 編集未保存フラグをおろす
    _editController.notifySaved();

    // ViewState のリストを、InputData に変換する
    final InputTaskList<ITask> currentITaskList =
    taskState.data.toInputTaskList();

    // position に -1 、各パラメータに null を指定して、 SaveTaskChangesUseCase
    // を起動する
    await _saveTaskChangesUseCase.execute(
      taskInputData: TaskReviewInputData.withoutChanges(
        current: currentITaskList.pass(),
      ),
    );
  }

  /// 下書きを破棄する
  Future<void> discardDraft({required TaskRec taskRec}) async {
    // 編集未保存フラグをおろす
    _editController.notifyDiscarded();
    await _discardDraftUseCase.execute(taskRec: taskRec);
  }
}
