import 'package:collection/collection.dart';
import 'package:custom_core_types/custom_core_types.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:three_tasks/data_foundation/value_object/review.dart';
import 'package:three_tasks/data_foundation/task_base/task_base.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/data_foundation/value_object/task_recurrence.dart';
import 'package:three_tasks/domain/value_object/task_title.dart';

part 'i_task.freezed.dart';

/// タスクの InputData の sealed class
sealed class ITask extends TaskBase {
  /// タスクの期間の単位
  TaskRec get rec;

  TaskTitle get title;

  int get id;

  bool get isChecked;

  int get labelId;

  /// タスクのレビュー
  Review get review;

  ITask Function() get copy;
}

/// 日単位タスクの InputData
@freezed
abstract class IDailyTask with DailyTaskBase, _$IDailyTask implements ITask {
  const IDailyTask._();

  const factory IDailyTask({
    required TaskTitle title,
    required Date date,
    required int id,
    required bool isChecked,
    required int labelId,
    required Review review,
  }) = _IDailyTask;

  @override
  IDailyTask Function() get copy => () => copyWith();
}

/// 週単位タスクの InputData
@freezed
abstract class IWeeklyTask with WeeklyTaskBase, _$IWeeklyTask implements ITask {
  const IWeeklyTask._();

  const factory IWeeklyTask({
    required TaskTitle title,
    required UniqueWeek week,
    required int id,
    required bool isChecked,
    required int labelId,
    required Review review,
  }) = _IWeeklyTask;

  @override
  IWeeklyTask Function() get copy => () => copyWith();
}

/// 月単位タスクの InputData
@freezed
abstract class IMonthlyTask
    with MonthlyTaskBase, _$IMonthlyTask
    implements ITask {
  const IMonthlyTask._();

  const factory IMonthlyTask({
    required TaskTitle title,
    required Month month,
    required int id,
    required bool isChecked,
    required int labelId,
    required Review review,
  }) = _IMonthlyTask;

  @override
  IMonthlyTask Function() get copy => () => copyWith();
}

/// 年単位タスクの InputData
@freezed
abstract class IYearlyTask with YearlyTaskBase, _$IYearlyTask implements ITask {
  const IYearlyTask._();

  const factory IYearlyTask({
    required TaskTitle title,
    required int year,
    required int id,
    required bool isChecked,
    required int labelId,
    required Review review,
  }) = _IYearlyTask;

  @override
  IYearlyTask Function() get copy => () => copyWith();
}
