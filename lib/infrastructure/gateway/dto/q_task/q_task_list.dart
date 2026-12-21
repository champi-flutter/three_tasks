import 'package:custom_core_types/custom_core_types.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/domain/entity/e_task/e_task.dart';
import 'package:three_tasks/infrastructure/gateway/dto/q_task/converter/e_to_q_task.dart';
import 'package:three_tasks/infrastructure/gateway/dto/q_task/q_task.dart';


sealed class QueryTaskList<QTaskType extends QTask>
    extends TaskListBase<QTaskType> {
  QueryTaskList._fromList(List<QTaskType> list)
      : super.fromIterable(list.length, list);

  QueryTaskList._callDeepCopy(List<ListEntry<QTaskType>> entryList)
      : super.callDeepCopy(
          entryList,
          (QTaskType qTask) => qTask.copy() as QTaskType,
        );

  /// 新しいインスタンスをスナップショットとして渡す
  QueryTaskListSnapshot<QTaskType> pass();
}

/// クエリ用日次タスクリストの DTOの生成方法の限定
class _QueryDailyTaskList extends QueryTaskList<QDailyTask> {
  _QueryDailyTaskList._fromList(super.list) : super._fromList();

  _QueryDailyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  QueryTaskListSnapshot<QDailyTask> pass() => QueryTaskListSnapshot._(
        _QueryDailyTaskList._callDeepCopy(
          toEntryList(),
        ),
      );
}

/// 週次タスクリストの DTO の生成方法の限定
class _QueryWeeklyTaskList extends QueryTaskList<QWeeklyTask> {
  _QueryWeeklyTaskList._fromList(super.list) : super._fromList();

  _QueryWeeklyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  QueryTaskListSnapshot<QWeeklyTask> pass() => QueryTaskListSnapshot._(
        _QueryWeeklyTaskList._callDeepCopy(
          toEntryList(),
        ),
      );
}

/// 月次タスクリストの DTO の生成方法の限定
class _QueryMonthlyTaskList extends QueryTaskList<QMonthlyTask> {
  _QueryMonthlyTaskList._fromList(super.list) : super._fromList();

  _QueryMonthlyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  QueryTaskListSnapshot<QMonthlyTask> pass() => QueryTaskListSnapshot._(
        _QueryMonthlyTaskList._callDeepCopy(
          toEntryList(),
        ),
      );
}

/// 年次タスクリストの DTO の生成方法の限定
class _QueryYearlyTaskList extends QueryTaskList<QYearlyTask> {
  _QueryYearlyTaskList._fromList(super.list) : super._fromList();

  _QueryYearlyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  QueryTaskListSnapshot<QYearlyTask> pass() => QueryTaskListSnapshot._(
        _QueryYearlyTaskList._callDeepCopy(
          toEntryList(),
        ),
      );
}

class QueryTaskListSnapshot<QTaskType extends QTask> {
  final QueryTaskList<QTaskType> data;

  const QueryTaskListSnapshot._(this.data);
}

// QueryTaskList の生成手段
// エンティティからの生成
extension CreateQueryDailyTaskListFromEntity on List<EDailyTask> {
  QueryTaskList<QDailyTask> toQueryTaskList() {
    // List<QDailyTask> に変換する
    // （Iterable のままでも、FixedList.fromIterable で toList されるのでどちらでもいい）
    final list = map<QDailyTask>(EToQTask.toQDailyTask).toList(growable: false);
    return _QueryDailyTaskList._fromList(list);
  }
}

extension CreateQueryWeeklyTaskListFromEntity on List<EWeeklyTask> {
  QueryTaskList<QWeeklyTask> toQueryTaskList() {
    // List<QWeeklyTask> に変換する
    // （Iterable のままでも、FixedList.fromIterable で toList されるのでどちらでもいい）
    final list =
        map<QWeeklyTask>(EToQTask.toQWeeklyTask).toList(growable: false);
    return _QueryWeeklyTaskList._fromList(list);
  }
}

extension CreateQueryMonthlyTaskListFromEntity on List<EMonthlyTask> {
  QueryTaskList<QMonthlyTask> toQueryTaskList() {
    // List<QMonthlyTask> に変換する
    // （Iterable のままでも、FixedList.fromIterable で toList されるのでどちらでもいい）
    final list =
        map<QMonthlyTask>(EToQTask.toQMonthlyTask).toList(growable: false);
    return _QueryMonthlyTaskList._fromList(list);
  }
}

extension CreateQueryYearlyTaskListFromEntity on List<EYearlyTask> {
  QueryTaskList<QYearlyTask> toQueryTaskList() {
    // List<QYearlyTask> に変換する
    // （Iterable のままでも、FixedList.fromIterable で toList されるのでどちらでもいい）
    final list =
        map<QYearlyTask>(EToQTask.toQYearlyTask).toList(growable: false);
    return _QueryYearlyTaskList._fromList(list);
  }
}

extension CreateQueryDailyTaskListFromIterable on Iterable<QDailyTask> {
  QueryTaskList<QDailyTask> toQueryTaskList() =>
      _QueryDailyTaskList._fromList(asList(growable: false));
}

extension CreateQueryWeeklyTaskFromIterable on Iterable<QWeeklyTask> {
  QueryTaskList<QWeeklyTask> toQueryTaskList() =>
      _QueryWeeklyTaskList._fromList(asList(growable: false));
}

extension CreateQueryMonthlyTaskFromIterable on Iterable<QMonthlyTask> {
  QueryTaskList<QMonthlyTask> toQueryTaskList() =>
      _QueryMonthlyTaskList._fromList(asList(growable: false));
}

extension CreateQueryYearlyTaskFromIterable on Iterable<QYearlyTask> {
  QueryTaskList<QYearlyTask> toQueryTaskList() =>
      _QueryYearlyTaskList._fromList(asList(growable: false));
}
