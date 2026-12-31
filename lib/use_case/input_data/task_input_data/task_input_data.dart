import 'package:custom_core_types/custom_core_types.dart';
import 'package:flutter/foundation.dart';
import 'package:three_tasks/domain/value_object/task_list_position.dart';
import 'package:three_tasks/domain/value_object/task_title.dart';
import 'package:three_tasks/use_case/input_data/i_task/i_task.dart';
import 'package:three_tasks/use_case/input_data/i_task/input_task_list.dart';
import 'package:three_tasks/use_case/input_data/value_object/task_list_position_input.dart';

/// タスクリストの InputData
@immutable
sealed class TaskInputData<ITaskType extends ITask> {
  TaskInputData({
    required this.current,
    required int position,
    required String? newTitle,
    required this.newChecked,
    required this.newLabelId,
    required this.newResult,
    required this.newNext,
    required this.newFirstDate,
  })  : _position = TaskListPositionInput(position),
        newTitle = newTitle == null ? null : TaskTitle(newTitle);

  TaskInputData.withoutChanges({required this.current})
      : _position = TaskListPositionInput(-1),
        newTitle = null,
        newChecked = null,
        newLabelId = null,
        newResult = null,
        newNext = null,
        newFirstDate = null;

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
  final TaskTitle? newTitle;

  /// チェックされているかどうか
  final bool? newChecked;

  /// 登録されているラベルの ID
  ///
  /// ラベル未登録の状態を null => -1 に変更
  final int? newLabelId;

  /// 週タスクの週の開始日
  final Date? newFirstDate;

  /// 「結果」
  final String? newResult;

  /// 「次回の方略」
  final String? newNext;
}

/// タスクリストの InputData
@immutable
final class TaskChangesInputData<ITaskType extends ITask>
    extends TaskInputData<ITaskType> {
  TaskChangesInputData({
    required super.current,
    required super.position,
    required super.newTitle,
    required super.newChecked,
    required super.newLabelId,
    super.newFirstDate,
  }) : super(newResult: null, newNext: null);

  TaskChangesInputData.weekly({
    required super.current,
    required super.position,
    required super.newTitle,
    required super.newChecked,
    required super.newLabelId,
    required super.newFirstDate,
  }) : super(newResult: null, newNext: null);

  TaskChangesInputData.withoutChanges({
    required super.current,
  }) : super.withoutChanges();
}

// /// 週タスクリストの InputData
// @immutable
// final class WeeklyTaskChangesInputData<ITaskType extends ITask>
//     extends TaskInputData<ITaskType> {
//   WeeklyTaskChangesInputData({
//     required super.current,
//     required super.position,
//     required super.newTitle,
//     required super.newChecked,
//     required super.newLabelId,
//     required super.newFirstDate,
//   }) : super(newResult: null, newNext: null);
//
//   WeeklyTaskChangesInputData.withoutChanges({
//     required super.current,
//   }) : super.withoutChanges();
// }

/// タスクリストの InputData
@immutable
final class TaskReviewInputData<ITaskType extends ITask>
    extends TaskInputData<ITaskType> {
  TaskReviewInputData({
    required super.current,
    required super.position,
    required super.newResult,
    required super.newNext,
  }) : super(
          newTitle: null,
          newChecked: null,
          newLabelId: null,
          newFirstDate: null,
        );

  TaskReviewInputData.withoutChanges({
    required super.current,
  }) : super.withoutChanges();
}
