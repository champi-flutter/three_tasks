import 'package:custom_core_types/custom_core_types.dart';
import 'package:three_tasks/data_foundation/label_base/label_list.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/domain/entity/e_label/e_label.dart';
import 'package:three_tasks/domain/entity/e_setting/e_page_setting.dart';
import 'package:three_tasks/domain/entity/e_task/e_task.dart';
import 'package:three_tasks/data_foundation/value_object/task_recurrence.dart';
import 'package:three_tasks/domain/entity/e_task/e_task_list.dart';

/// データ層へのアクセスポート
abstract class DataRepository {

  // todo フェッチ
  /// ラベルデータをフェッチするメソッド
  Future<Result<LabelList<ELabel>, Exception>> fetchLabel();

  /// その時点でキャッシュされている対象 [targetDate] の日次タスクの出力を呼び出す
  ///
  /// 出力を呼び出した場合は `true` を、キャッシュされていない場合は `false` を返す。
  Future<Result<bool, Exception>> outputCurrentDailyCache({
    required Date targetDate,
  });

  /// その時点でキャッシュされている対象 [targetDate] の週次タスクの出力を呼び出す
  ///
  /// 出力を呼び出した場合は `true` を、キャッシュされていない場合は `false` を返す。
  Future<Result<bool, Exception>> outputCurrentWeeklyCache({
    required Date targetDate,
  });

  /// その時点でキャッシュされている対象 [targetMonth] の月次タスクの出力を呼び出す
  ///
  /// 出力を呼び出した場合は `true` を、キャッシュされていない場合は `false` を返す。
  Future<Result<bool, Exception>> outputCurrentMonthlyCache({
    required Month targetMonth,
  });

  /// その時点でキャッシュされている対象 [targetYear] の年次タスクの出力を呼び出す
  ///
  /// 出力を呼び出した場合は `true` を、キャッシュされていない場合は `false` を返す。
  Future<Result<bool, Exception>> outputCurrentYearlyCache({
    required int targetYear,
  });

  /// 指定日付の日単位タスクをフェッチするメソッド
  ///  - キャッシュがあればそれを返す。
  ///  - キャッシュされていない場合は、データソースにクエリする。
  Future<Result<ETaskListSnapshot<EDailyTask>, Exception>> fetchDailyTasks({
    required Date targetDate,
  });

  /// 週単位タスクフェッチメソッド
  ///
  /// DB からデータを取得して、ストリームに流す。
  ///
  /// 基本はキャッシュを参照するが、参照したい日付がキャッシュにない場合にこのメソッドを
  /// 呼び出す。
  Future<Result<ETaskListSnapshot<EWeeklyTask>, Exception>> fetchWeeklyTasks({
    required Date targetDate,
  });

  /// 指定月の月単位タスクをフェッチするメソッド
  ///  - キャッシュがあればそれを返す。
  ///  - キャッシュされていない場合は、データソースにクエリする。
  Future<Result<ETaskListSnapshot<EMonthlyTask>, Exception>> fetchMonthlyTasks({
    required Month targetMonth,
  });

  /// 指定年の年単位タスクをフェッチするメソッド
  ///  - キャッシュがあればそれを返す。
  ///  - キャッシュされていない場合は、データソースにクエリする。
  Future<Result<ETaskListSnapshot<EYearlyTask>, Exception>> fetchYearlyTasks({
    required int targetYear,
  });

  /// 各種設定値をフェッチする
  Future<Result<ESettingsMap, Exception>> fetchSettings();

  // todo 書き換え

  ///
  Future<Result<List<int>, Exception>> identifyWeeklyTask();

  /// タスク情報変更保存メソッド
  Future<Result<void, Exception>> saveTaskChanges({
    required ETaskListSnapshot updatingETaskList,
  });

  /// 変更をキャッシュするプライベートメソッド
  ///
  /// [parameterList] のインデックスに対応した場所にキャッシュされる。
  ///
  /// 変更の反映の完了まで await する。
  Future<Result<void, Exception>> cacheTaskChanges(ETaskListSnapshot updatingETaskList);

  // /// 週タスク固有の情報変更保存メソッド
  // ///
  // /// `ListEntry<EWeeklyTask>` の可変長リストを渡す
  // Future<Result<void, Exception>> saveWeeklyTaskChanges({
  //   required WeeklyTaskList<EWeeklyTask> updatingETaskList,
  // });

  /// 週単位タスクの firstDate を書き換えるメソッド
  Future<Result<void, Exception>> updateWeeklyTasksFirstDate({
    required Map<int, Date> idFirstDateMap,
  });

  /// ラベル情報変更保存メソッド
  ///
  ///
  Future<Result<void, Exception>> saveLabelChanges({
    required List<ELabel> changedLabels,
    required bool shouldReflect,
  });

  /// 新しいラベルの枠を作成し、その ID を返す
  Future<Result<void, Exception>> createNewLabel({
    required String title,
    required ETask firstETask,
  });

  /// 新しい値を当てはめずに、現在のキャッシュを流す
  Future<Result<void, Exception>> outputCurrentTaskCache(TaskRec rec);

  /// 各種設定を初期化する
  Future<Result<ESettingsMap, Exception>> initSettings({
    required int length,
  });

  /// 設定値の変更を保存する
  Future<Result<void, Exception>> saveSettingChanges({
    required EPageSetting ePageSetting,
  });

  /// 日単位タスクのアクセスを通知する
  void notifyDailyTaskAccess({required Date date});

  /// 週単位タスクのアクセスを通知する
  void notifyWeeklyTaskAccess({required UniqueWeek week});

  /// 月単位タスクのアクセスを通知する
  void notifyMonthlyTaskAccess({required Month month});

  /// 年単位タスクのアクセスを通知する
  void notifyYearlyTaskAccess({required int year});
}
