import 'package:custom_core_types/custom_core_types.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/data_foundation/value_object/task_recurrence.dart';
import 'package:three_tasks/domain/entity/e_task/e_task.dart';

/// タスクリストのエンティティ
sealed class ETaskList<ETaskType extends ETask>
    extends TaskListBase<ETaskType> {
  /// [Iterable] から [ETaskList] を生成するコンストラクタ
  ETaskList._fromIterable(Iterable<ETaskType> iterable)
      : super.fromIterable(
          3, // ドメインルール
          _validatedIterable(iterable),
        ) {
    _setPosition();
  }

  /// Iterable の要素数を検証する
  static Iterable<T> _validatedIterable<T>(Iterable<T> iterable) {
    if (iterable.length != 3) {
      throw ArgumentError(
        "[ETaskList._fromIterable] 要素数が不適当です。"
        " expected: 3, actual: ${iterable.length}",
      );
    }
    return iterable;
  }

  /// [TaskListTempMap] から [ETaskList] を生成するコンストラクタ
  ETaskList._fromTempMap(ETaskListTempMap<ETaskType> tempMap)
      : super.fromTempMap(tempMap) {
    _setPosition();
  }

  /// 同じ値の新しい参照を生成するコンストラクタ
  ETaskList._callDeepCopy(List<ListEntry<ETaskType>> entryList)
      : super.callDeepCopy(
          entryList,
          (ETaskType eTask) => eTask.copy() as ETaskType,
        );

  /// タスクをID順に配置するドメインロジック
  void _setPosition() => sort(
        (taskEntryA, taskEntryB) =>
            taskEntryA.value.id.compareTo(taskEntryB.value.id),
      );

  /// 新しい参照を Snapshot として渡す
  ETaskListSnapshot<ETaskType> pass();
}

/// 日次タスクリストのエンティティ
final class _EDailyTaskList extends ETaskList<EDailyTask> {
  _EDailyTaskList._fromIterable(super.iterable) : super._fromIterable();

  _EDailyTaskList._fromTempMap(super.tempMap) : super._fromTempMap();

  _EDailyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  ETaskListSnapshot<EDailyTask> pass() => ETaskListSnapshot._(
        _EDailyTaskList._callDeepCopy(toEntryList()),
      );
}

/// 週次タスクリストのエンティティ
final class _EWeeklyTaskList extends ETaskList<EWeeklyTask> {
  _EWeeklyTaskList._fromIterable(super.iterable) : super._fromIterable();

  _EWeeklyTaskList._fromTempMap(super.tempMap) : super._fromTempMap();

  _EWeeklyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  ETaskListSnapshot<EWeeklyTask> pass() => ETaskListSnapshot._(
        _EWeeklyTaskList._callDeepCopy(toEntryList()),
      );
}

/// 月次タスクリストのエンティティ
final class _EMonthlyTaskList extends ETaskList<EMonthlyTask> {
  _EMonthlyTaskList._fromIterable(super.iterable) : super._fromIterable();

  _EMonthlyTaskList._fromTempMap(super.tempMap) : super._fromTempMap();

  _EMonthlyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  ETaskListSnapshot<EMonthlyTask> pass() => ETaskListSnapshot._(
        _EMonthlyTaskList._callDeepCopy(toEntryList()),
      );
}

/// 年次タスクリストのエンティティ
final class _EYearlyTaskList extends ETaskList<EYearlyTask> {
  _EYearlyTaskList._fromIterable(super.iterable) : super._fromIterable();

  _EYearlyTaskList._fromTempMap(super.tempMap) : super._fromTempMap();

  _EYearlyTaskList._callDeepCopy(super.entryList) : super._callDeepCopy();

  @override
  ETaskListSnapshot<EYearlyTask> pass() => ETaskListSnapshot._(
        _EYearlyTaskList._callDeepCopy(toEntryList()),
      );
}

class ETaskListSnapshot<ETaskType extends ETask> {
  final ETaskList<ETaskType> data;

  const ETaskListSnapshot._(this.data);
}

extension CreateEDailyTaskListFromIterable on Iterable<EDailyTask> {
  ETaskList<EDailyTask> toETaskList() => _EDailyTaskList._fromIterable(
        asList(growable: false),
      );
}

extension CreateEWeeklyTaskListFromIterable on Iterable<EWeeklyTask> {
  ETaskList<EWeeklyTask> toETaskList() => _EWeeklyTaskList._fromIterable(
        asList(growable: false),
      );
}

/// 週タスクの AbsentEntry のリストを設置する
ETaskList<EWeeklyTask> setEWeeklyTaskListAbsentEntry ({required Date date}){
  final tempList = List.generate(3, (_) => EWeeklyTask.absentEntry(date: date));
  return tempList.toETaskList();
}

extension CreateEMonthlyTaskListFromIterable on Iterable<EMonthlyTask> {
  ETaskList<EMonthlyTask> toETaskList() => _EMonthlyTaskList._fromIterable(
        asList(growable: false),
      );
}

extension CreateEYearlyTaskListFromIterable on Iterable<EYearlyTask> {
  ETaskList<EYearlyTask> toETaskList() => _EYearlyTaskList._fromIterable(
        asList(growable: false),
      );
}

// ETaskList<ETask> buildETaskListFromIterable(
//   Iterable<ETask> iterable,
// ) =>
//     switch (iterable) {
//       Iterable<EDailyTask>() => _EDailyTaskList._fromIterable(iterable),
//       Iterable<EWeeklyTask>() => _EWeeklyTaskList._fromIterable(iterable),
//       Iterable<EMonthlyTask>() => _EMonthlyTaskList._fromIterable(iterable),
//       Iterable<EYearlyTask>() => _EYearlyTaskList._fromIterable(iterable),
//       _ => throw ArgumentError("[buildETaskListFromIterable] 引数が無効です"),
//     };

extension CreateETaskListFromTempMap on ETaskListTempMap<ETask> {
  ETaskList<ETask> toETaskList() {
    final ETaskListTempMap tempMap = this;
    return switch(tempMap){
      ETaskListTempMap<EDailyTask>() => _EDailyTaskList._fromTempMap(tempMap),
      ETaskListTempMap<EWeeklyTask>() => _EWeeklyTaskList._fromTempMap(tempMap),
      ETaskListTempMap<EMonthlyTask>() =>
          _EMonthlyTaskList._fromTempMap(tempMap),
      ETaskListTempMap<EYearlyTask>() => _EYearlyTaskList._fromTempMap(tempMap),
    };
  }
}

extension CreateEDailyTaskListFromTempMap on ETaskListTempMap<EDailyTask> {
  ETaskList<EDailyTask> toETaskList() => _EDailyTaskList._fromTempMap(this);
}

extension CreateEWeeklyTaskListFromTempMap on ETaskListTempMap<EWeeklyTask> {
  ETaskList<EWeeklyTask> toETaskList() => _EWeeklyTaskList._fromTempMap(this);
}

extension CreateEMonthlyTaskListFromTempMap on ETaskListTempMap<EMonthlyTask> {
  ETaskList<EMonthlyTask> toETaskList() => _EMonthlyTaskList._fromTempMap(this);
}

extension CreateEYearlyTaskListFromTempMap on ETaskListTempMap<EYearlyTask> {
  ETaskList<EYearlyTask> toETaskList() => _EYearlyTaskList._fromTempMap(this);
}

// /// [ETaskListTempMap] から [ETaskList] を生成する
// ///
// /// 生成されるインスタンスは必ずジェネリクスにサブクラスを指定する。
// ETaskList<ETask> buildETaskListFromTempMap(
//   ETaskListTempMap<ETask> tempMap,
// ) =>
//     switch (tempMap) {
//       ETaskListTempMap<EDailyTask>() => _EDailyTaskList._fromTempMap(tempMap),
//       ETaskListTempMap<EWeeklyTask>() => _EWeeklyTaskList._fromTempMap(tempMap),
//       ETaskListTempMap<EMonthlyTask>() =>
//         _EMonthlyTaskList._fromTempMap(tempMap),
//       ETaskListTempMap<EYearlyTask>() => _EYearlyTaskList._fromTempMap(tempMap),
//       // _ => throw ArgumentError("[buildETaskListFromTempMap] 引数が無効です"),
//     };

ETaskListTempMap<ETask> buildETaskListTempMap(TaskRec rec) => switch (rec) {
      TaskRec.day => _EDailyTaskListTempMap(),
      TaskRec.week => _EWeeklyTaskListTempMap(),
      TaskRec.month => _EMonthlyTaskListTempMap(),
      TaskRec.year => _EYearlyTaskListTempMap(),
    };

sealed class ETaskListTempMap<ETaskType extends ETask>
    extends TaskListTempMap<ETaskType> {
  ETaskListTempMap() : super(3);
}

final class _EDailyTaskListTempMap extends ETaskListTempMap<EDailyTask> {}

final class _EWeeklyTaskListTempMap extends ETaskListTempMap<EWeeklyTask> {}

final class _EMonthlyTaskListTempMap extends ETaskListTempMap<EMonthlyTask> {}

final class _EYearlyTaskListTempMap extends ETaskListTempMap<EYearlyTask> {}
