import 'package:custom_core_types/custom_core_types.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/domain/entity/e_task/e_task.dart';
import 'package:three_tasks/domain/entity/e_task/e_task_list.dart';
import 'package:three_tasks/use_case/output_data/o_task/converter/e_to_o_task.dart';
import 'package:three_tasks/use_case/output_data/o_task/o_task.dart';

/// タスクリストの OutputData
///
/// 出力される 3 つのタスクを扱う。
sealed class OutputTaskList<OTaskType extends OTask> extends TaskListBase<OTaskType> {

  /// [Iterable] から [OutputTaskList] を生成するコンストラクタ
  OutputTaskList._fromIterable(Iterable<OTaskType> iterable)
      : super.fromIterable(
          3, // 出力ルール
          iterable,
        );

  /// 同じ値の新しい参照を生成するコンストラクタ
  OutputTaskList._callDeepCopy(List<ListEntry<OTaskType>> entryList)
      : super.callDeepCopy(
          entryList,
          (OTaskType oTask) => oTask.copy() as OTaskType,
        );

  /// 新しい参照を渡す
  OutputTaskListSnapshot<OTaskType> pass();
}

/// 日次タスクリストの出力 DTO の生成方法の限定
class _OutputDailyTaskList extends OutputTaskList<ODailyTask>{
  _OutputDailyTaskList._fromIterable(super.iterable): super._fromIterable();
  _OutputDailyTaskList._callDeepCopy(super.entryList): super._callDeepCopy();

  @override
  OutputTaskListSnapshot<ODailyTask> pass() => OutputTaskListSnapshot._(
    _OutputDailyTaskList._callDeepCopy(
      toEntryList(),
    ),
  );
}

/// 週次タスクリストの出力 DTO の生成方法の限定
class _OutputWeeklyTaskList extends OutputTaskList<OWeeklyTask>{
  _OutputWeeklyTaskList._fromIterable(super.iterable): super._fromIterable();
  _OutputWeeklyTaskList._callDeepCopy(super.entryList): super._callDeepCopy();

  @override
  OutputTaskListSnapshot<OWeeklyTask> pass() => OutputTaskListSnapshot._(
    _OutputWeeklyTaskList._callDeepCopy(
      toEntryList(),
    ),
  );
}

/// 月次タスクリストの出力 DTO の生成方法の限定
class _OutputMonthlyTaskList extends OutputTaskList<OMonthlyTask>{
  _OutputMonthlyTaskList._fromIterable(super.iterable): super._fromIterable();
  _OutputMonthlyTaskList._callDeepCopy(super.entryList): super._callDeepCopy();

  @override
  OutputTaskListSnapshot<OMonthlyTask> pass() => OutputTaskListSnapshot._(
    _OutputMonthlyTaskList._callDeepCopy(
      toEntryList(),
    ),
  );
}

/// 年次タスクリストの出力 DTO の生成方法の限定
class _OutputYearlyTaskList extends OutputTaskList<OYearlyTask>{
  _OutputYearlyTaskList._fromIterable(super.iterable): super._fromIterable();
  _OutputYearlyTaskList._callDeepCopy(super.entryList): super._callDeepCopy();

  @override
  OutputTaskListSnapshot<OYearlyTask> pass() => OutputTaskListSnapshot._(
    _OutputYearlyTaskList._callDeepCopy(
      toEntryList(),
    ),
  );
}

class OutputTaskListSnapshot<OTaskType extends OTask> {
  /// [OutputTaskList.pass] によって、新たなインスタンスを渡される（O(n)）。
  final OutputTaskList<OTaskType> data;

  const OutputTaskListSnapshot._(this.data);
}

extension CreateOutputDailyTaskList on ETaskList<EDailyTask> {
  OutputTaskList<ODailyTask> toOutputTaskList() {
    return mapValues<ODailyTask>(EToOTask.toODailyTask)
        .toListAs<OutputTaskList<ODailyTask>>(
      _OutputDailyTaskList._fromIterable,
    );
  }
}

extension CreateOutputWeeklyTaskList on ETaskList<EWeeklyTask> {
  OutputTaskList<OWeeklyTask> toOutputTaskList() {
    return mapValues<OWeeklyTask>(EToOTask.toOWeeklyTask)
        .toListAs<OutputTaskList<OWeeklyTask>>(
      _OutputWeeklyTaskList._fromIterable,
    );
  }
}

extension CreateOutputMonthlyTaskList on ETaskList<EMonthlyTask> {
  OutputTaskList<OMonthlyTask> toOutputTaskList() {
    return mapValues<OMonthlyTask>(EToOTask.toOMonthlyTask)
        .toListAs<OutputTaskList<OMonthlyTask>>(
      _OutputMonthlyTaskList._fromIterable,
    );
  }
}

extension CreateOutputYearlyTaskList on ETaskList<EYearlyTask> {
  OutputTaskList<OYearlyTask> toOutputTaskList() {
    return mapValues<OYearlyTask>(EToOTask.toOYearlyTask)
        .toListAs<OutputTaskList<OYearlyTask>>(
      _OutputYearlyTaskList._fromIterable,
    );
  }
}
