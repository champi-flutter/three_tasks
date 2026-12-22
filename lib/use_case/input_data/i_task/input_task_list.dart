import 'package:three_tasks/presentation/controller/dto/converter/v_to_i_task.dart';
import 'package:three_tasks/presentation/view_state/v_task/task_list_view_state.dart';
import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';
import 'package:three_tasks/use_case/input_data/i_task/i_task.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:custom_core_types/custom_core_types.dart';

/// タスクリストの InputData
///
/// 出力される 3 つのタスクを扱う。
sealed class InputTaskList<ITaskType extends ITask>
    extends TaskListBase<ITaskType> {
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
  InputTaskListSnapshot<ITaskType> pass();
}

/// 日次タスクリストの出力 DTO の生成方法の限定
class _InputDailyTaskList extends InputTaskList<IDailyTask> {
  _InputDailyTaskList._fromIterable(super.iterable) : super._fromIterable();

  _InputDailyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  InputTaskListSnapshot<IDailyTask> pass() => InputTaskListSnapshot._(
        _InputDailyTaskList._callDeepCopy(
          toEntryList(),
        ),
      );
}

/// 週次タスクリストの出力 DTO の生成方法の限定
class _InputWeeklyTaskList extends InputTaskList<IWeeklyTask> {
  _InputWeeklyTaskList._fromIterable(super.iterable) : super._fromIterable();

  _InputWeeklyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  InputTaskListSnapshot<IWeeklyTask> pass() => InputTaskListSnapshot._(
        _InputWeeklyTaskList._callDeepCopy(
          toEntryList(),
        ),
      );
}

/// 月次タスクリストの出力 DTO の生成方法の限定
class _InputMonthlyTaskList extends InputTaskList<IMonthlyTask> {
  _InputMonthlyTaskList._fromIterable(super.iterable) : super._fromIterable();

  _InputMonthlyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  InputTaskListSnapshot<IMonthlyTask> pass() => InputTaskListSnapshot._(
        _InputMonthlyTaskList._callDeepCopy(
          toEntryList(),
        ),
      );
}

/// 年次タスクリストの出力 DTO の生成方法の限定
class _InputYearlyTaskList extends InputTaskList<IYearlyTask> {
  _InputYearlyTaskList._fromIterable(super.iterable) : super._fromIterable();

  _InputYearlyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  InputTaskListSnapshot<IYearlyTask> pass() => InputTaskListSnapshot._(
        _InputYearlyTaskList._callDeepCopy(
          toEntryList(),
        ),
      );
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

extension CreateInputTaskList on TaskListViewState<VTask> {
  InputTaskList<ITask> toInputTaskList() {
    final InputTaskList Function(Iterable<ITask>) buildFromIterable =
        (Iterable<ITask> iterable) => switch (iterable) {
              Iterable<IDailyTask> daily =>
                _InputDailyTaskList._fromIterable(daily),
              Iterable<IWeeklyTask> weekly =>
                _InputWeeklyTaskList._fromIterable(weekly),
              Iterable<IMonthlyTask> monthly =>
                _InputMonthlyTaskList._fromIterable(monthly),
              Iterable<IYearlyTask> yearly =>
                _InputYearlyTaskList._fromIterable(yearly),
              _ => throw ArgumentError(
                  "[TaskListViewState.toInputTaskList] Iterable<ITask> の実体が ITask のままになっています。",
                )
            };
    return mapValues<ITask>(VToITask.toITask)
        .toListAs<InputTaskList<ITask>>(buildFromIterable);
  }
}

extension CreateInputDailyTaskList on TaskListViewState<VDailyTask> {
  InputTaskList<IDailyTask> toInputTaskList() {
    return mapValues<IDailyTask>(VToITask.toIDailyTask)
        .toListAs<InputTaskList<IDailyTask>>(
      _InputDailyTaskList._fromIterable,
    );
  }
}

extension CreateInputWeeklyTaskList on TaskListViewState<VWeeklyTask> {
  InputTaskList<IWeeklyTask> toInputTaskList() {
    return mapValues<IWeeklyTask>(VToITask.toIWeeklyTask)
        .toListAs<InputTaskList<IWeeklyTask>>(
      _InputWeeklyTaskList._fromIterable,
    );
  }
}

extension CreateInputMonthlyTaskList on TaskListViewState<VMonthlyTask> {
  InputTaskList<IMonthlyTask> toInputTaskList() {
    return mapValues<IMonthlyTask>(VToITask.toIMonthlyTask)
        .toListAs<InputTaskList<IMonthlyTask>>(
      _InputMonthlyTaskList._fromIterable,
    );
  }
}

extension CreateInputYearlyTaskList on TaskListViewState<VYearlyTask> {
  InputTaskList<IYearlyTask> toInputTaskList() {
    return mapValues<IYearlyTask>(VToITask.toIYearlyTask)
        .toListAs<InputTaskList<IYearlyTask>>(
      _InputYearlyTaskList._fromIterable,
    );
  }
}
