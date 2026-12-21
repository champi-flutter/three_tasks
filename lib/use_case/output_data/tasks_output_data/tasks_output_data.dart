import 'package:custom_core_types/custom_core_types.dart';
import 'package:flutter/foundation.dart';
import 'package:three_tasks/use_case/output_data/o_task/o_task.dart';
import 'package:three_tasks/use_case/output_data/o_task/output_task_list.dart';

/// タスクの OutputData の基底クラス
abstract class TaskOutputData<K, Task extends OTask>
    extends SnapshotMapSnapshot<K, OutputTaskList<Task>,
        OutputTaskListSnapshot<Task>> {
  TaskOutputData(
    super.data,
  ) : super(
          onPass: (task) => task.pass(),
          onData: (snapshot) => snapshot.data,
        );
}

/// 日単位タスクの OutputData
class DailyTaskOutputData extends TaskOutputData<Date, ODailyTask> {
  DailyTaskOutputData(super.data) : super();
}

/// 週単位タスクの OutputData
class WeeklyTaskOutputData extends TaskOutputData<UniqueWeek, OWeeklyTask> {
  WeeklyTaskOutputData(super.data) : super();
}

/// 月単位タスクの OutputData
class MonthlyTaskOutputData extends TaskOutputData<Month, OMonthlyTask> {
  MonthlyTaskOutputData(super.data) : super();
}

/// 年単位タスクの OutputData
class YearlyTaskOutputData extends TaskOutputData<int, OYearlyTask> {
  YearlyTaskOutputData(super.data) : super();
}
