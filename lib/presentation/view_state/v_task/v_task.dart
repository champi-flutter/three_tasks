import 'package:custom_core_types/custom_core_types.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:three_tasks/data_foundation/value_object/review.dart';
import 'package:three_tasks/data_foundation/task_base/task_base.dart';
import 'package:three_tasks/data_foundation/value_object/task_recurrence.dart';
import 'package:three_tasks/domain/value_object/task_title.dart';

part 'v_task.freezed.dart';

/// 2026/06/04 変更: 全てのタスククラスの継承先を sealed で作る
///
/// 2026/06/04 変更: sealedクラス自体を freezed で定義すると、riverpod_generator
/// との兼ね合いが悪いので、継承先を freezed で個別に生成
sealed class VTask extends TaskBase {
  /// タスクの期間の単位
  TaskRec get rec;

  TaskTitle get title;

  int get id;

  bool get isChecked;

  int get labelId;

  /// タスクのレビュー
  Review get review;

  /// データ受信済みかどうか
  bool get isFetched;

  VTask Function() get copy;
}

/// 日単位のタスククラス
@freezed
abstract class VDailyTask with DailyTaskBase, _$VDailyTask implements VTask {
  const VDailyTask._();

  const factory VDailyTask({
    required TaskTitle title,
    required Date date,
    required int id,
    required bool isChecked,
    required int labelId,
    required Review review,
    required bool isFetched,
  }) = _VDailyTask;

  /// 日単位タスクの仮データを生成するファクトリ
  factory VDailyTask.placeholder({required Date date}) => VDailyTask(
        title: TaskTitle.empty(),
        date: date,
        id: -1,
        isChecked: false,
        labelId: -1,
        review: Review(result: null, next: null),
        isFetched: true,
      );

  @override
  VDailyTask Function() get copy => () => copyWith();
}

/// 週単位のタスククラス
@freezed
abstract class VWeeklyTask with WeeklyTaskBase, _$VWeeklyTask implements VTask {
  const VWeeklyTask._();

  const factory VWeeklyTask({
    required TaskTitle title,
    required UniqueWeek week,
    required int id,
    required bool isChecked,
    required int labelId,
    required Review review,
    required bool isFetched,
    required bool isPlaceholder2,
    required bool shouldIdentify,
    required bool willRemainPlaceholder2,
  }) = _VWeeklyTask;

  /// 週単位タスクの仮データを生成するファクトリ
  factory VWeeklyTask.placeholder(Date targetDate) => VWeeklyTask(
        title: TaskTitle.empty(),
        week:
            UniqueWeek.fromDate(currentDate: targetDate, firstDate: targetDate),
        id: -1,
        isChecked: false,
        labelId: -1,
        review: Review(result: null, next: null),
        isFetched: true,
        isPlaceholder2: false,
        shouldIdentify: false,
        willRemainPlaceholder2: false,
      );

  /// **編集可能な** 週単位タスクの仮データを生成するファクトリ
  ///
  /// 最初のフェッチを済ませた後の仮データで、[id] は `-2` 。
  ///
  /// （「週単位タスク」のみ最初のフェッチで何も返されない場合がある。）
  factory VWeeklyTask.placeholder2(Date currentDate) => VWeeklyTask(
        title: TaskTitle.empty(),
        week: UniqueWeek.fromDate(
          currentDate: currentDate,
          firstDate: currentDate,
        ),
        id: -2,
        isChecked: false,
        labelId: -1,
        review: Review(result: null, next: null),
        isFetched: false,
        isPlaceholder2: true,
        shouldIdentify: false,
        willRemainPlaceholder2: true,
      );

  @override
  VWeeklyTask Function() get copy => () => copyWith();
}

/// 月単位のタスククラス
@freezed
abstract class VMonthlyTask
    with MonthlyTaskBase, _$VMonthlyTask
    implements VTask {
  const VMonthlyTask._();

  const factory VMonthlyTask({
    required TaskTitle title,
    required Month month,
    required int id,
    required bool isChecked,
    required int labelId,
    required Review review,
    required bool isFetched,
  }) = _VMonthlyTask;

  /// 週単位タスクの仮データを生成するファクトリ
  factory VMonthlyTask.placeholder() => VMonthlyTask(
        title: TaskTitle.empty(),
        month: thisMonth,
        id: -1,
        isChecked: false,
        labelId: -1,
        review: Review(result: null, next: null),
        isFetched: true,
      );

  @override
  VMonthlyTask Function() get copy => () => copyWith();
}

/// 年単位のタスククラス
@freezed
abstract class VYearlyTask with YearlyTaskBase, _$VYearlyTask implements VTask {
  const VYearlyTask._();

  const factory VYearlyTask({
    required TaskTitle title,
    required int year,
    required int id,
    required bool isChecked,
    required int labelId,
    required Review review,
    required bool isFetched,
  }) = _VYearlyTask;

  /// 週単位タスクの仮データを生成するファクトリ
  factory VYearlyTask.placeholder() => VYearlyTask(
        title: TaskTitle.empty(),
        year: thisYear,
        id: -1,
        isChecked: false,
        labelId: -1,
        review: Review(result: null, next: null),
        isFetched: true,
      );

  @override
  VYearlyTask Function() get copy => () => copyWith();
}

extension VTaskListExtension on List<VTask> {
  /// データ未受信状態かどうか
  bool get isDisabled => any((task) => !task.isFetched);
}
