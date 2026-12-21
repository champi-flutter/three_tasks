
import 'package:three_tasks/presentation/controller/dto/converter/v_to_i_task.dart';
import 'package:three_tasks/presentation/view_state/v_task/task_list_view_state.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';
import 'package:three_tasks/use_case/input_data/i_task/i_task.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:custom_core_types/custom_core_types.dart';

/// タスクリストの InputData
///
/// 出力される 3 つのタスクを扱う。
class InputTaskList<ITaskType extends ITask> extends TaskListBase<ITaskType> {

  /// [Iterable] から [InputTaskList] を生成するコンストラクタ
  InputTaskList._fromIterable(Iterable<ITaskType> iterable)
      : super.fromIterable(
          3, // 入力ルール
          iterable,
        );

  /// 同じ値の新しい参照を生成するコンストラクタ
  InputTaskList._callDeepCopy(List<ListEntry<ITaskType>> entryList)
      : super.callDeepCopy(entryList, (iTask) => iTask.copy() as ITaskType);

  /// 新しい参照を渡す
  InputTaskListSnapshot<ITaskType> pass() => InputTaskListSnapshot._(
        InputTaskList._callDeepCopy(toEntryList()),
      );

// /// [InputTaskListSnapshot] を渡す
// InputTaskListSnapshot passSnapshot() =>
//     InputTaskListSnapshot._(toEntryList());
}

/// [InputTaskList] のその時点での状態を格納するクラス
class InputTaskListSnapshot<ITaskType extends ITask> {
  final InputTaskList<ITaskType> data;

  const InputTaskListSnapshot._(this.data);
}

// extension CreateInputTaskList on TaskListViewState<VTask> {
//   InputTaskList<ITask> toInputTaskList() {
//     return mapValues<ITask>(VToITask.toITask)
//         .toListAs<InputTaskList<ITask>>(
//       InputTaskList<ITask>._fromIterable,
//     );
//   }
// }

extension CreateInputDailyTaskList on TaskListViewState<VDailyTask> {
  InputTaskList<IDailyTask> toInputTaskList() {
    return mapValues<IDailyTask>(VToITask.toIDailyTask)
        .toListAs<InputTaskList<IDailyTask>>(
      InputTaskList<IDailyTask>._fromIterable,
    );
  }
}

extension CreateInputWeeklyTaskList on TaskListViewState<VWeeklyTask> {
  InputTaskList<IWeeklyTask> toInputTaskList() {
    return mapValues<IWeeklyTask>(VToITask.toIWeeklyTask)
        .toListAs<InputTaskList<IWeeklyTask>>(
      InputTaskList<IWeeklyTask>._fromIterable,
    );
  }
}

extension CreateInputMonthlyTaskList on TaskListViewState<VMonthlyTask> {
  InputTaskList<IMonthlyTask> toInputTaskList() {
    return mapValues<IMonthlyTask>(VToITask.toIMonthlyTask)
        .toListAs<InputTaskList<IMonthlyTask>>(
      InputTaskList<IMonthlyTask>._fromIterable,
    );
  }
}

extension CreateInputYearlyTaskList on TaskListViewState<VYearlyTask> {
  InputTaskList<IYearlyTask> toInputTaskList() {
    return mapValues<IYearlyTask>(VToITask.toIYearlyTask)
        .toListAs<InputTaskList<IYearlyTask>>(
      InputTaskList<IYearlyTask>._fromIterable,
    );
  }
}
