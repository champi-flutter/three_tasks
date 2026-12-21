import 'package:custom_core_types/custom_core_types.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/data_foundation/value_object/task_recurrence.dart';
import 'package:three_tasks/domain/entity/e_task/e_task.dart';
import 'package:three_tasks/domain/entity/e_task/e_task_list.dart';
import 'package:three_tasks/use_case/input_boundary/save_task_changes/draft/draft_task_changes_use_case.dart';
import 'package:three_tasks/use_case/input_data/i_task/converter/i_to_e_task.dart';
import 'package:three_tasks/use_case/input_data/i_task/i_task.dart';
import 'package:three_tasks/use_case/input_data/i_task/input_task_list.dart';
import 'package:three_tasks/use_case/input_data/task_input_data/converter/task_input_converter.dart';
import 'package:three_tasks/use_case/input_data/task_input_data/task_input_data.dart';
import 'package:three_tasks/use_case/output_boundary/daily_tasks_presenter.dart';
import 'package:three_tasks/use_case/output_boundary/monthly_tasks_presenter.dart';
import 'package:three_tasks/use_case/output_boundary/weekly_tasks_presenter.dart';
import 'package:three_tasks/use_case/output_boundary/yearly_tasks_presenter.dart';
import 'package:three_tasks/use_case/output_data/o_task/o_task.dart';
import 'package:three_tasks/use_case/output_data/o_task/output_task_list.dart';
import 'package:three_tasks/use_case/output_data/tasks_output_data/tasks_output_data.dart';

/// タスク情報の変更を下書きとして保有する処理フローを実装するクラス
class DraftTaskChangesInteractor
    with NotificationFromUseCase
    implements DraftTaskChangesUseCase {
  // todo コンストラクタ
  DraftTaskChangesInteractor({
    required NotificationService notificationService,
    required LoadingService loadingService,
    required DailyTasksPresenter dailyTasksPresenter,
    required WeeklyTasksPresenter weeklyTasksPresenter,
    required MonthlyTasksPresenter monthlyTasksPresenter,
    required YearlyTasksPresenter yearlyTasksPresenter,
  })  : _dailyTasksPresenter = dailyTasksPresenter,
        _weeklyTasksPresenter = weeklyTasksPresenter,
        _monthlyTasksPresenter = monthlyTasksPresenter,
        _yearlyTasksPresenter = yearlyTasksPresenter,
        notificationService = notificationService,
        _loadingService = loadingService;

  // todo 依存先
  /// 日単位タスクの受信データを反映させるポート
  final DailyTasksPresenter _dailyTasksPresenter;

  /// 週単位タスクの受信データを反映させるポート
  final WeeklyTasksPresenter _weeklyTasksPresenter;

  /// 月単位タスクの受信データを反映させるポート
  final MonthlyTasksPresenter _monthlyTasksPresenter;

  /// 年単位タスクの受信データを反映させるポート
  final YearlyTasksPresenter _yearlyTasksPresenter;

  /// ローディングの呼び出し口
  final LoadingService _loadingService;

  /// 通知送信先（[NotificationUseCase]）のインスタンス
  @override
  final NotificationService notificationService;

  /// タスク情報の変更を下書きとして保有する処理フロー
  ///
  /// 変更の反映の完了まで `await` する。
  @override
  Future<Result<void, Exception>> execute({
    required TaskInputData draftInputData,
  }) =>
      _loadingService.loadAsync<Result<void, Exception>>(
        () async {
          try {
            final ETaskList<ETask> draft = _adaptInputDataToEntity(
              draftInputData,
            );
            // データを出力する
            await _outputTasks(draft.pass());
            return Success(null);
          } catch (e, st) {
            final errorMsg = "$e\n$st";
            notifyError(content: errorMsg, specifiesLayer: true);
            return Failure(Exception(errorMsg));
          }
        },
      );

  ETaskList<ETask> _adaptInputDataToEntity(
    TaskInputData draftInputData,
  )
  // 折りたたみ用
  {
    // InputData に含まれるタスクリスト
    final InputTaskList inputTaskList = draftInputData.current.data;
    // ListEntry の index と value の組み合わせを一時保存するための Map
    final ETaskListTempMap<ETask> draftTemp = buildETaskListTempMap(
      inputTaskList.rec,
    );

    // InputData をエンティティに変換する
    for (final currentITaskEntry in inputTaskList) {
      final int targetIndex = currentITaskEntry.index;
      // エンティティのタスクに変換する
      ETask eTask = IToETask.toETask(currentITaskEntry.value);
      // 変更対象のタスクの値を更新する
      final int? targetPosition = draftInputData.position?.value;
      if (targetIndex == targetPosition) {
        eTask.updateByInputData(draftInputData);
      }
      draftTemp[targetIndex] = eTask;
    }
    return draftTemp.toETaskList();
  }

  /// データを出力するプライベートメソッド
  Future<void> _outputTasks(ETaskListSnapshot<ETask> newDraft) async {
    switch (newDraft.data) {
      case ETaskList<EDailyTask> dailyDraft:
        // region
        // 日毎の OutputTaskList の Map
        final Map<Date, OutputTaskList<ODailyTask>> outputTaskListMap = {};
        // エンティティを OutputData に変換する
        final outputTaskList = dailyDraft.toOutputTaskList();
        // 対象 Date に ↑ の参照を当てはめる
        outputTaskListMap[dailyDraft.headTask.date] = outputTaskList;
        // Presenter に OutputData を渡す
        await _dailyTasksPresenter.present(
          DailyTaskOutputData(
            outputTaskListMap,
          ),
        );
        // endregion
      case ETaskList<EWeeklyTask> weeklyDraft:
        // region
        // 週毎の OutputTaskList の Map
        final Map<UniqueWeek, OutputTaskList<OWeeklyTask>> outputTaskListMap = {};
        // エンティティを OutputData に変換する
        final outputTaskList = weeklyDraft.toOutputTaskList();
        // 対象 UniqueWeek に ↑ の参照を当てはめる
        outputTaskListMap[weeklyDraft.headTask.week] = outputTaskList;
        // Presenter に OutputData を渡す
        await _weeklyTasksPresenter.present(
          WeeklyTaskOutputData(
            outputTaskListMap,
          ),
        );
        // endregion
      case ETaskList<EMonthlyTask> monthlyDraft:
        // region
        // 月毎の OutputTaskList の Map
        final Map<Month, OutputTaskList<OMonthlyTask>> outputTaskListMap = {};
        // エンティティを OutputData に変換する
        final outputTaskList = monthlyDraft.toOutputTaskList();
        // 対象 Month に ↑ の参照を当てはめる
        outputTaskListMap[monthlyDraft.headTask.month] = outputTaskList;
        // Presenter に OutputData を渡す
        await _monthlyTasksPresenter.present(
          MonthlyTaskOutputData(
            outputTaskListMap,
          ),
        );
        // endregion
      case ETaskList<EYearlyTask> yearlyDraft:
        // region
        // 年毎の OutputTaskList の Map
        final Map<int, OutputTaskList<OYearlyTask>> outputTaskListMap = {};
        // エンティティを OutputData に変換する
        final outputTaskList = yearlyDraft.toOutputTaskList();
        // 対象 int （年） に ↑ の参照を当てはめる
        outputTaskListMap[yearlyDraft.headTask.year] = outputTaskList;
        // Presenter に OutputData を渡す
        await _yearlyTasksPresenter.present(
          YearlyTaskOutputData(
            outputTaskListMap,
          ),
        );
        // endregion
    }
  }

// ETaskList<ETask> _adaptInputData(TaskInputData draftInputData) {
//   // このメソッドの中だけで呼ぶローカル関数
//   ETaskList<ETaskType> _adaptInputDataToEntity<ETaskType extends ETask>(
//     TaskInputData draftInputData,
//     ETaskList<ETaskType> Function(ETaskListTempMap<ETaskType>) constructor,
//   )
//   // 折りたたみ用
//   {
//     // ListEntry の index と value の組み合わせを一時保存するための Map
//     final ETaskListTempMap<ETaskType> draftTemp = ETaskListTempMap();
//
//     // InputData をエンティティに変換する
//     for (final currentITaskEntry in draftInputData.current.data) {
//       final int targetIndex = currentITaskEntry.index;
//       // エンティティのタスクに変換する
//       ETaskType eTask =
//           IToETask.toETask(currentITaskEntry.value) as ETaskType;
//       // 変更対象のタスクの値を更新する
//       if (targetIndex == draftInputData.position) {
//         eTask.updateByInputData(draftInputData);
//       }
//       draftTemp[targetIndex] = eTask;
//     }
//     return buildETaskListFromTempMap(draftTemp);
//   }
//
//   return switch (draftInputData.current.data.rec) {
//     TaskRec.day => _adaptInputDataToEntity<EDailyTask>(
//         draftInputData,
//         EDailyTaskList.fromTempMap,
//       ),
//     TaskRec.week => _adaptInputDataToEntity<EWeeklyTask>(draftInputData),
//     TaskRec.month => _adaptInputDataToEntity<EMonthlyTask>(draftInputData),
//     TaskRec.year => _adaptInputDataToEntity<EYearlyTask>(draftInputData),
//   };
// }
}

bool _genTest(List<int> a, List<int> b) {
  bool isValid = false;
  int sumA = a.fold<int>(0, (acc, value) => acc + value);
  int sumB = b.fold<int>(0, (acc, value) => acc + value);
  final sum = sumA * sumB;
  isValid = sum % 2 == 0;
  return isValid;
}
