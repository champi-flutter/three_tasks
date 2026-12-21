import 'package:custom_core_types/custom_core_types.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/presentation/view_state/v_task/converter/to_v_task.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';
import 'package:three_tasks/use_case/output_data/o_task/o_task.dart';
import 'package:three_tasks/use_case/output_data/o_task/output_task_list.dart';

/// View 層で表示する 3 つのタスクを扱うリストクラス
class TaskListViewState<VTaskType extends VTask>
    extends TaskListBase<VTaskType> {
  TaskListViewState.placeholder(VTaskType placeholder)
      : super.fromIterable(3, [
          placeholder,
          placeholder,
          placeholder,
        ]);

  /// [Iterable] から [TaskListViewState] を生成するコンストラクタ
  TaskListViewState._fromIterable(Iterable<VTaskType> iterable)
      : super.fromIterable(
          3, // Presentation ルール
          iterable,
        );

  /// 同じ値の新しい参照を生成するコンストラクタ
  TaskListViewState._callDeepCopy(List<ListEntry<VTaskType>> entryList)
      : super.callDeepCopy(
          entryList,
          (VTaskType vTask) => vTask.copy() as VTaskType,
        );

  /// 新しい参照を渡す
  TaskListViewStateSnapshot<VTaskType> pass() => TaskListViewStateSnapshot._(
        TaskListViewState<VTaskType>._callDeepCopy(
          toEntryList(),
        ),
      );
}

class TaskListViewStateSnapshot<VTaskType extends VTask> {
  final TaskListViewState<VTaskType> data;

  const TaskListViewStateSnapshot._(this.data);
}

extension CreateDailyTaskListViewState on OutputTaskList<ODailyTask> {
  TaskListViewState<VDailyTask> toTaskListViewState() {
    return mapValues<VDailyTask>(OToVTask.toVDailyTask)
        .toListAs<TaskListViewState<VDailyTask>>(
      TaskListViewState<VDailyTask>._fromIterable,
    );
  }
}

extension CreateWeeklyTaskListViewState on OutputTaskList<OWeeklyTask> {
  TaskListViewState<VWeeklyTask> toTaskListViewState() {
    return mapValues<VWeeklyTask>(OToVTask.toVWeeklyTask)
        .toListAs<TaskListViewState<VWeeklyTask>>(
      TaskListViewState<VWeeklyTask>._fromIterable,
    );
  }
}

extension CreateMonthlyTaskListViewState on OutputTaskList<OMonthlyTask> {
  TaskListViewState<VMonthlyTask> toTaskListViewState() {
    return mapValues<VMonthlyTask>(OToVTask.toVMonthlyTask)
        .toListAs<TaskListViewState<VMonthlyTask>>(
      TaskListViewState<VMonthlyTask>._fromIterable,
    );
  }
}

extension CreateYearlyTaskListViewState on OutputTaskList<OYearlyTask> {
  TaskListViewState<VYearlyTask> toTaskListViewState() {
    return mapValues<VYearlyTask>(OToVTask.toVYearlyTask)
        .toListAs<TaskListViewState<VYearlyTask>>(
      TaskListViewState<VYearlyTask>._fromIterable,
    );
  }
}
