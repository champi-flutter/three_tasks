
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/presentation/view_state/v_task/task_list_view_state.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';

import 'package:custom_core_types/custom_core_types.dart';

/// ViewState を更新するインターフェース
///  - [K] : [update] を呼ぶ key
sealed class TasksViewStateUpdater<K, Task extends VTask> {
  void update(Map<K, TaskListViewStateSnapshot<Task>> newData);
}

abstract class DailyTasksViewStateUpdater extends TasksViewStateUpdater<Date, VDailyTask>{}

abstract class WeeklyTasksViewStateUpdater{
  void update(Map<UniqueWeek, WeeklyTaskList<VWeeklyTask>> newData);
}

abstract class MonthlyTasksViewStateUpdater extends TasksViewStateUpdater<Month, VMonthlyTask>{}

abstract class YearlyTasksViewStateUpdater extends TasksViewStateUpdater<int, VYearlyTask>{}