import 'package:custom_core_types/custom_core_types.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/data_foundation/value_object/task_recurrence.dart';
import 'package:three_tasks/domain/entity/e_task/e_task.dart';
import 'package:three_tasks/domain/entity/e_task/e_task_list.dart';
import 'package:three_tasks/domain/value_object/task_title.dart';
import 'package:three_tasks/use_case/input_boundary/confirm_whether_to_change_first_date/confirm_whether_to_change_first_date_use_case.dart';
import 'package:three_tasks/use_case/input_boundary/save_task_changes/save_task_changes_use_case.dart';
import 'package:three_tasks/use_case/input_data/i_task/converter/i_to_e_task.dart';
import 'package:three_tasks/use_case/input_data/i_task/i_task.dart';
import 'package:three_tasks/use_case/input_data/i_task/input_task_list.dart';
import 'package:three_tasks/use_case/input_data/task_input_data/converter/task_input_converter.dart';
import 'package:three_tasks/use_case/input_data/task_input_data/task_input_data.dart';
import 'package:three_tasks/use_case/repository_interface/data_repository.dart';

/// タスク情報の変更を保存する処理フローを実装するクラス
class SaveTaskChangesInteractor
    with NotificationFromUseCase
    implements SaveTaskChangesUseCase {
  SaveTaskChangesInteractor({
    required DataRepository dataRepository,
    required ConfirmWhetherToChangeFirstDateUseCase
        confirmWhetherToChangeFirstDateUseCase,
    required NotificationService notificationService,
    required LoadingService loadingService,
  })  : _repository = dataRepository,
        _confirmWhetherToChangeFirstDateUseCase =
            confirmWhetherToChangeFirstDateUseCase,
        notificationService = notificationService,
        _loadingService = loadingService;

  /// [DataRepository] のインスタンス
  final DataRepository _repository;

  final ConfirmWhetherToChangeFirstDateUseCase
      _confirmWhetherToChangeFirstDateUseCase;

  /// ローディングの呼び出し口
  final LoadingService _loadingService;

  /// 通知送信先（[NotificationUseCase]）のインスタンス
  @override
  final NotificationService notificationService;

  /// タスク情報の変更を保存する処理フロー
  ///   1. パラメータの [VTask] を [DTask] に変換する
  ///   2. リポジトリにテータの保存を依頼する
  ///   3. キャッシュハンドラの `update` を実行する
  ///
  /// 変更の反映の完了まで `await` する。
  ///
  /// [newTitle]、[newChecked]、[newLabelId] のいずれかと、
  /// 変更を受けるタスク（[targetVTask]）を指定する。
  @override
  Future<void> execute({
    required TaskInputData taskInputData,
  }) =>
      _loadingService.loadAsync(
        () async {
          try {
            // region 例外処理本体
            // InputData に格納された変更前のタスクリスト情報
            final InputTaskList<ITask> currentTaskList =
                taskInputData.current.data;
            // ListEntry の index と value の組み合わせを一時保存するための Map
            final ETaskListTempMap eTaskListTemp = buildETaskListTempMap(
              currentTaskList.rec,
            );

            // 週タスクの AbsentEntry に変更があるか
            bool shouldIdentifyWeeklyTasks = false;

            // タイトルが全変更されたかどうか
            bool isTitleFullyChanged = false;

            // InputData をエンティティに変換する
            for (final currentITaskEntry in currentTaskList) {
              final int targetIndex = currentITaskEntry.index;
              // エンティティのタスクに変換する
              ETask eTask = IToETask.toETask(currentITaskEntry.value);
              // 変更対象のタスクの値を更新する（変更対象が指定されていない場合もある）
              final int? targetPosition = taskInputData.position?.value;
              // 変更対象
              if (targetIndex == targetPosition) {
                // 週タスクが AbsentEntry からの変更かどうか
                if (eTask is EWeeklyTask && eTask.shouldIdentify) {
                  shouldIdentifyWeeklyTasks = true;
                }
                // タイトルが全変更されたかどうか
                isTitleFullyChanged = _isTitleFullyChanged(
                  newTitle: taskInputData.newTitle,
                  currentTitle: currentITaskEntry.value.title,
                );
                // 変更内容で ETask の中身を更新する
                eTask.updateByInputData(taskInputData);
              }
              eTaskListTemp[targetIndex] = eTask;
            }

            // 週タスクの AbsentEntry に変更があった場合
            if (shouldIdentifyWeeklyTasks) {
              await _identifyWeeklyTask(eTaskListTemp);
            }

            // 一時 Map から TaskList を生成する
            final updatingETaskList = eTaskListTemp.toETaskList();
            // リポジトリにデータの保存を依頼する
            final Result<void, Exception> result =
                await _repository.saveTaskChanges(
              updatingETaskList: updatingETaskList.pass(),
            );
            // 失敗を通知する
            switch (result) {
              // region
              case Success():
                break;
              case Failure(
                  exception: final Exception exc,
                  methodName: final String? methodName,
                ):
                final Exception fetchExc = fetchError(methodName: methodName);
                notifyError(content: "$exc\n$fetchExc");
              // endregion
            }

            //
            if (isTitleFullyChanged) {
              switch (currentTaskList.rec) {
                case TaskRec.day:
                // todo ラベルの変更など（2026/12/31）
                case TaskRec.week:
                  // 週の開始日を変更するかを尋ねるプロセスを実行する
                  await _confirmWhetherToChangeFirstDateUseCase.execute();
                case TaskRec.month:
                case TaskRec.year:
              }
            }
            // endregion
          } catch (e, st) {
            notifyError(
              content: "[SaveTaskChangesInteractor]\n" "$e\n$st",
              specifiesLayer: true,
            );
          }
        },
      );

  /// 週タスクの AbsentEntry に値が入った際の、タスク ID 決定プロセス
  Future<void> _identifyWeeklyTask(ETaskListTempMap tempMap) async {
    // リポジトリに新しい週タスクの枠の作成を依頼し、ID を 3 つ受け取る
    final Result<List<int>, Exception> identified =
        await _repository.identifyWeeklyTask();

    switch (identified) {
      case Success(value: final newIdList):
        // 受け取った ID リストのインデックスで操作
        for (int i = 0; i < newIdList.length; i++) {
          final eTaskTemp = tempMap[i];
          if (eTaskTemp is EWeeklyTask) {
            // 対象インデックスの ID を tempMap の同じインデックスのタスクに当てはめる
            tempMap[i] = eTaskTemp.identifyAbsentEntryAs(
              newIdList[i],
            );
          } else {
            throw ArgumentError(
              "[_identifyWeeklyTask] "
              "引数の要素が EWeeklyTask として認識していません。",
            );
          }
        }
      case Failure(
          exception: final Exception exc,
          methodName: final String? methodName,
        ):
        final Exception fetchExc = fetchError(methodName: methodName);
        throw Exception("$exc\n$fetchExc");
    }
  }

  bool _isTitleFullyChanged({
    required TaskTitle? newTitle,
    required TaskTitle currentTitle,
  }) =>
      newTitle != null && newTitle.isAllChanged(currentTitle);
}
