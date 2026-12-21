import 'package:three_tasks/domain/value_object/task_list_position.dart';
import 'package:three_tasks/use_case/input_data/i_task/i_task.dart';
import 'package:three_tasks/use_case/input_data/i_task/input_task_list.dart';
import 'package:three_tasks/use_case/input_data/value_object/task_list_position_input.dart';

/// タスクリストの InputData
class TaskInputData<ITaskType extends ITask> {
  TaskInputData({
    required this.current,
    required int position,
    this.newTitle,
    this.newChecked,
    this.newLabelId,
  }) : _position = TaskListPositionInput(position);

  /// 変更前
  final InputTaskListSnapshot<ITaskType> current;

  /// 座
  final TaskListPositionInput _position;

  /// 座
  ///
  /// 座が指定されなかった場合、 null を返す
  TaskListPosition? get position =>
      _position.isAssigned ? TaskListPosition(_position.value) : null;

  /// タスクタイトル
  final String? newTitle;

  /// チェックされているかどうか
  final bool? newChecked;

  /// 登録されているラベルの ID
  ///
  /// ラベル未登録の状態を null => -1 に変更
  final int? newLabelId;
}
