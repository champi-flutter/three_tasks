import 'package:three_tasks/data_foundation/value_object/review.dart';
import 'package:three_tasks/infrastructure/drivers/db/database.dart';
import 'package:three_tasks/infrastructure/gateway/dto/q_task/q_task.dart';
import 'package:three_tasks/infrastructure/gateway/dto/q_task/q_task_list.dart';

class TableToQTask {
  /// [DayTask]（テーブルクラス）から [DDailyTask]（クエリ用 DTO）へ変換
  static QDailyTask toQDailyTask(DayTask rawData) {
    return QDailyTask(
      title: rawData.title,
      // 2026/06/08 変更: カラムの型の変換に対応
      dateInt: rawData.date,
      id: rawData.id,
      isChecked: rawData.isChecked,
      labelId: rawData.labelId,
      review: Review(
        result: rawData.result,
        next: rawData.next,
      ),
    );
  }

  /// [DayTask]（テーブルクラス）の List から [QDailyTask]（クエリ用 DTO）の
  /// List へ変換
  static QueryTaskList<QDailyTask> toQDailyTaskList(List<DayTask> rawDataList) {
    final qTaskListTemp = rawDataList.map(toQDailyTask).toList();
    return qTaskListTemp.toQueryTaskList();
  }

  /// [WeeklyTask]（テーブルクラス）から [QWeeklyTask]（クエリ用 DTO）へ変換
  static QWeeklyTask toQWeeklyTask(WeeklyTask rawData) {
    return QWeeklyTask(
      title: rawData.title,
      firstDateInt: rawData.firstDate,
      id: rawData.id,
      isChecked: rawData.isChecked,
      labelId: rawData.labelId,
      review: Review(
        result: rawData.result,
        next: rawData.next,
      ),
    );
  }

  /// [WeeklyTask]（テーブルクラス）の List から [QWeeklyTask]（クエリ用 DTO）の
  /// List へ変換
  static QueryTaskList<QWeeklyTask> toQWeeklyTaskList(List<WeeklyTask> rawDataList) {
    final qTaskListTemp = rawDataList.map(toQWeeklyTask).toList();
    return qTaskListTemp.toQueryTaskList();
  }

  /// [MonthlyTask]（テーブルクラス）から [QMonthlyTask]（クエリ用 DTO）へ変換
  static QMonthlyTask toQMonthlyTask(MonthlyTask rawData) {
    return QMonthlyTask(
      title: rawData.title,
      // 2026/06/08 変更: カラムの型の変換に対応
      monthInt: rawData.month,
      id: rawData.id,
      isChecked: rawData.isChecked,
      labelId: rawData.labelId,
      review: Review(
        result: rawData.result,
        next: rawData.next,
      ),
    );
  }

  /// [MonthlyTask]（テーブルクラス）の List から [QMonthlyTask]（クエリ用 DTO）の
  /// List へ変換
  static QueryTaskList<QMonthlyTask> toQMonthlyTaskList(List<MonthlyTask> rawDataList) {
    final qTaskListTemp = rawDataList.map(toQMonthlyTask).toList();
    return qTaskListTemp.toQueryTaskList();
  }

  /// [YearlyTask]（テーブルクラス）から [QYearlyTask]（クエリ用 DTO）へ変換
  static QYearlyTask toQYearlyTask(YearlyTask rawData) {
    return QYearlyTask(
      title: rawData.title,
      // 2026/06/08 変更: カラムの型の変換に対応
      year: rawData.year,
      id: rawData.id,
      isChecked: rawData.isChecked,
      labelId: rawData.labelId,
      review: Review(
        result: rawData.result,
        next: rawData.next,
      ),
    );
  }

  /// [YearlyTask]（テーブルクラス）の List から [QYearlyTask]（クエリ用 DTO）の
  /// List へ変換
  static QueryTaskList<QYearlyTask> toQYearlyTaskList(List<YearlyTask> rawDataList) {
    final qTaskListTemp = rawDataList.map(toQYearlyTask).toList();
    return qTaskListTemp.toQueryTaskList();
  }

  TableToQTask._();
}
