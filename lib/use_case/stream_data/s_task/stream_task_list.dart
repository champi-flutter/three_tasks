import 'package:custom_core_types/custom_core_types.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/data_foundation/value_object/task_recurrence.dart';
import 'package:three_tasks/domain/entity/e_task/e_task.dart';

/// ストリームが扱うタスクのリストクラス
sealed class StreamTaskList<ETaskType extends ETask>
    extends TaskListBase<ETaskType> {
  StreamTaskList._fromIterable(Iterable<ETaskType> iterable)
      : super.fromIterable(iterable.length, iterable);

  StreamTaskList._callDeepCopy(List<ListEntry<ETaskType>> entryList)
      : super.callDeepCopy(entryList, (task) => task.copy() as ETaskType);

  StreamTaskListSnapshot<ETaskType> pass();
}

/// 日次タスクリストのストリームタスクリスト
final class _StreamDailyTaskList extends StreamTaskList<EDailyTask> {
  _StreamDailyTaskList._fromIterable(super.iterable) : super._fromIterable();

  _StreamDailyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  StreamTaskListSnapshot<EDailyTask> pass() => StreamTaskListSnapshot._(
        _StreamDailyTaskList._callDeepCopy(toEntryList()),
      );
}

/// 週次タスクリストのストリームタスクリスト
final class _StreamWeeklyTaskList extends StreamTaskList<EWeeklyTask> {
  _StreamWeeklyTaskList._fromIterable(super.iterable) : super._fromIterable();

  _StreamWeeklyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  StreamTaskListSnapshot<EWeeklyTask> pass() => StreamTaskListSnapshot._(
        _StreamWeeklyTaskList._callDeepCopy(toEntryList()),
      );
}

/// 月次タスクリストのストリームタスクリスト
final class _StreamMonthlyTaskList extends StreamTaskList<EMonthlyTask> {
  _StreamMonthlyTaskList._fromIterable(super.iterable) : super._fromIterable();

  _StreamMonthlyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  StreamTaskListSnapshot<EMonthlyTask> pass() => StreamTaskListSnapshot._(
        _StreamMonthlyTaskList._callDeepCopy(toEntryList()),
      );
}

/// 年次タスクリストのストリームタスクリスト
final class _StreamYearlyTaskList extends StreamTaskList<EYearlyTask> {
  _StreamYearlyTaskList._fromIterable(super.iterable) : super._fromIterable();

  _StreamYearlyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  StreamTaskListSnapshot<EYearlyTask> pass() => StreamTaskListSnapshot._(
        _StreamYearlyTaskList._callDeepCopy(toEntryList()),
      );
}

extension CreateStreamDailyTaskListFromIterable on Iterable<EDailyTask> {
  StreamTaskList<EDailyTask> toStreamTaskList() =>
      _StreamDailyTaskList._fromIterable(asList(growable: false));
}

extension CreateStreamWeeklyTaskListFromIterable on Iterable<EWeeklyTask> {
  StreamTaskList<EWeeklyTask> toStreamTaskList() =>
      _StreamWeeklyTaskList._fromIterable(asList(growable: false));
}

extension CreateStreamMonthlyTaskListFromIterable on Iterable<EMonthlyTask> {
  StreamTaskList<EMonthlyTask> toStreamTaskList() =>
      _StreamMonthlyTaskList._fromIterable(asList(growable: false));
}

extension CreateStreamYearlyTaskListFromIterable on Iterable<EYearlyTask> {
  StreamTaskList<EYearlyTask> toStreamTaskList() =>
      _StreamYearlyTaskList._fromIterable(asList(growable: false));
}

class StreamTaskListSnapshot<ETaskType extends ETask> {
  final StreamTaskList<ETaskType> data;

  const StreamTaskListSnapshot._(this.data);
}

// class StreamTaskList<TaskType extends ETask> extends ObjectListSnapshot<TaskType> {
//
//   /// ストリームが扱うタスクのリストクラス
//   StreamTaskList(super.list)
//       : rec = list.first.rec,
//         super(elementBuilder: (task) => task.copy() as TaskType);
//
//   final TaskRec rec;
// }
