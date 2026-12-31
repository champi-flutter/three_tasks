// import 'package:custom_core_types/custom_core_types.dart';
// import 'package:riverpod_wrapper/riverpod_wrapper.dart';
// import 'package:three_tasks/data_foundation/task_base/task_list.dart';
// import 'package:three_tasks/domain/entity/e_task/e_task.dart';
// import 'package:three_tasks/use_case/input_boundary/save_task_changes/save_weekly_task_changes_use_case.dart';
// import 'package:three_tasks/use_case/input_data/i_task/converter/i_to_e_task.dart';
// import 'package:three_tasks/use_case/input_data/i_task/i_task.dart';
// import 'package:three_tasks/use_case/input_data/task_input_data/task_input_data.dart';
// import 'package:three_tasks/use_case/interactor/converter/weekly_task_list_type_converter.dart';
// import 'package:three_tasks/use_case/repository_interface/data_repository.dart';
//
// /// 週単位タスク変更保存フローを実装するクラス
// class SaveWeeklyTaskChangesInteractor
//     with NotificationFromUseCase
//     implements SaveWeeklyTaskChangesUseCase {
//   SaveWeeklyTaskChangesInteractor({
//     required DataRepository dataRepository,
//     required NotificationService notificationService,
//     required LoadingService loadingService,
//   })  : _repository = dataRepository,
//         notificationService = notificationService,
//         _loadingService = loadingService;
//
//   /// [DataRepository] のインスタンス
//   final DataRepository _repository;
//
//   /// ローディングの呼び出し口
//   final LoadingService _loadingService;
//
//   /// 通知送信先（[NotificationUseCase]）のインスタンス
//   @override
//   final NotificationService notificationService;
//
//   /// タスク情報の変更を保存する処理フロー
//   ///   1. パラメータの [VTask] を [DTask] に変換する
//   ///   2. リポジトリにテータの保存を依頼する
//   ///   3. キャッシュハンドラの `update` を実行する
//   ///
//   /// 変更の反映の完了まで `await` する。
//   ///
//   /// [newTitle]、[newChecked]、[newLabelId] のいずれかと、
//   /// 変更を受けるタスク（[targetVTask]）を指定する。
//   @override
//   Future<void> execute({
//     required WeeklyTaskInputData taskListInputData,
//   }) =>
//       _loadingService.loadAsync(
//         () async {
//           try {
//             // 2026/11/25 修正: placeholder2 除去ロジックを外部化
//             final TaskList<EWeeklyTask> eTaskList = taskListInputData
//                 .toOriginal()
//                 .mapValues<EWeeklyTask>(IToETask.toEWeeklyTask)
//                 .toListAs(TaskList<EWeeklyTask>.fromIterable);
//
//             // 固定長に変換する
//             final WeeklyTaskList<EWeeklyTask> appliedETaskList =
//                 WeeklyTaskListTypeConverter.removePlaceholder2(eTaskList);
//
//             // リポジトリにデータの保存を依頼する
//             final Result<void, Exception> result =
//                 await _repository.saveWeeklyTaskChanges(
//               updatingETaskList: appliedETaskList,
//             );
//             // 保存が成功した場合に、キャッシュを更新する
//             switch (result) {
//               case Success():
//                 break;
//               case Failure(
//                   exception: final Exception exc,
//                   methodName: final String? methodName,
//                 ):
//                 final Exception fetchExc = fetchError(methodName: methodName);
//                 notifyError(content: "$exc\n$fetchExc");
//             }
//           } catch (e) {
//             notifyError(content: "$e", specifiesLayer: true);
//           }
//         },
//       );
// }
//
// // {
// //   SaveWeeklyTaskChangesInteractor({
// //     required SaveTaskChangesUseCase saveTaskChangesUseCase,
// //     required WeeklyTasksCacheHandler weeklyTasksCacheHandler,
// //     required DataRepository dataRepository,
// //     required NotificationService notificationService,
// //     required LoadingService loadingService,
// //   })  : _weeklyTasksCacheHandler = weeklyTasksCacheHandler,
// //         _repository = dataRepository,
// //         _saveTaskChangesUseCase = saveTaskChangesUseCase,
// //         notificationService = notificationService,
// //         _loadingService = loadingService;
// //
// //   /// タスク変更保存フローへのアクセス
// //   final SaveTaskChangesUseCase _saveTaskChangesUseCase;
// //
// //   /// 週単位タスクのキャッシュハンドラのインスタンス
// //   final WeeklyTasksCacheHandler _weeklyTasksCacheHandler;
// //
// //   /// [DataRepository] のインスタンス
// //   final DataRepository _repository;
// //
// //   /// ローディングの呼び出し口
// //   final LoadingService _loadingService;
// //
// //   /// 通知機能
// //   @override
// //   final NotificationService notificationService;
// //
// //   @override
// //   Future<Result<void, Exception>> execute({
// //     required TaskList<EWeeklyTask> updatedETaskList,
// //   }) =>
// //       _loadingService.loadAsync<Result<void, Exception>>(() async {
// //         try {
// //           // 週タスク特有の変更の検出とパラメータの事前抽出
// //           final analysis = _analyzeTaskInfo(taskInfo);
// //           List<WeeklyTaskUpdateParameter> updatedTaskInfo =
// //               analysis.updatedTaskInfo;
// //
// //           // todo キャッシュへのアクセスはリポジトリで行う（2026/09/09）＞＞
// //           // 開始日の変更を保存し、キャッシュを更新する
// //           await _applyFirstDateChanges(
// //             saveMap: analysis.firstDateChangeSaveMap,
// //             cacheMap: analysis.firstDateChangeCacheMap,
// //           );
// //
// //           // placeholder2 に入れられた値を反映させる（週タスクは TasksView に「空き」ができる）
// //           updatedTaskInfo = await _applyPlaceholderChanges(
// //             taskInfo: updatedTaskInfo,
// //             valuedPlaceholder: analysis.valuedPlaceholder,
// //           );
// //
// //           // パラメータを変換して SaveTaskChangesUseCase を実行する
// //           await _saveTaskChanges(updatedTaskInfo);
// //
// //           return Success(null);
// //         } catch (e) {
// //           notifyError(content: "[SaveWeeklyTaskChangesUseCase.execute]\n$e");
// //           return Failure(Exception("$e"));
// //         }
// //       });
// //
// //   /// [taskInfo] を探索し、週タスク特有の変更があったかを調べる。
// //   ({
// //     List<WeeklyTaskUpdateParameter> updatedTaskInfo,
// //     Map<int, Date> firstDateChangeSaveMap,
// //     Map<UniqueWeek, List<int>> firstDateChangeCacheMap,
// //     Map<int, Date> valuedPlaceholder,
// //   }) _analyzeTaskInfo(List<EWeeklyTask> taskInfo) {
// //     // 開始日変更保存用 Map（どのタスクの開始日がどの日になったか）
// //     // 【注意】key は、index ではなくタスクの ID 。
// //     final Map<int, Date> firstDateChangeSaveMap = {};
// //
// //     // 開始日が変更されたタスクの、キャッシュする形
// //     // （対象の UniqueWeek に変更されるタスクの ID のリスト）
// //     final Map<UniqueWeek, List<int>> firstDateChangeCacheMap = {};
// //
// //     // ID が -2 のタスクを抽出する枠
// //     // 対象 index の数だけ today を設置する
// //     final Map<int, Date> valuedPlaceholder = {};
// //
// //     // 新たなリストの枠を作成する
// //     List<WeeklyTaskUpdateParameter> resultTaskInfo = [...taskInfo];
// //
// //     // taskInfo を探索
// //     int index = -1;
// //     for (final eTask in taskInfo) {
// //       index++;
// //
// //       // 開始期が変更されたかどうか ----------------------------------------------
// //       final Date? newFirstDate = taskParameter.newStart;
// //       // 開始日が変更された場合
// //       if (newFirstDate != null) {
// //         // 変更を受けるタスクの ID
// //         final int changedTaskId = eTask.id;
// //         // 変更保存用に情報を組み込む
// //         firstDateChangeSaveMap[changedTaskId] = newFirstDate;
// //         // キャッシュの更新分にも格納する
// //         final UniqueWeek newWeek = UniqueWeek.fromDate(
// //           currentDate: newFirstDate,
// //           firstDate: newFirstDate,
// //         );
// //         // 変更キャッシュように組み込む
// //         firstDateChangeCacheMap.addNullable(
// //           key: newWeek,
// //           value: changedTaskId,
// //         );
// //
// //         resultTaskInfo = resultTaskInfo.copyVTaskWith(index)(
// //           week: newWeek,
// //         );
// //       }
// //
// //       // placeholder2 の状態からパラメータが変更されたかどうか -------------------
// //       // ID が -2 かどうか
// //       final bool isPlaceholder2 = eTask.id == -2;
// //       // インスタンスのパラメータが placeholder2 から変化しているかどうか（@freezed）
// //       final bool isChanged =
// //           eTask != VWeeklyTask.placeholder2(vTask.week.firstDateOfWeek);
// //       if (isPlaceholder2 && isChanged) {
// //         valuedPlaceholder[index] = today;
// //       }
// //     }
// //
// //     return (
// //       updatedTaskInfo: resultTaskInfo,
// //       firstDateChangeSaveMap: firstDateChangeSaveMap,
// //       firstDateChangeCacheMap: firstDateChangeCacheMap,
// //       valuedPlaceholder: valuedPlaceholder,
// //     );
// //   }
// //
// //   /// 開始日の変更を反映させる
// //   ///  - リポジトリにデータの保存を依頼する
// //   ///  - キャッシュハンドラでキャッシュを更新する
// //   Future<void> _applyFirstDateChanges({
// //     required Map<int, Date> saveMap,
// //     required Map<UniqueWeek, List<int>> cacheMap,
// //   })
// //   // 折りたたみ用
// //   async {
// //     if (saveMap.isEmpty || cacheMap.isEmpty) return;
// //
// //     // リポジトリに更新された分の保存を依頼する
// //     final _result = await _repository.updateWeeklyTasksFirstDate(
// //       idFirstDateMap: saveMap,
// //     );
// //
// //     // キャッシュを更新する
// //     switch (_result) {
// //       case Success():
// //         for (final newCacheEntry in cacheMap.entries) {
// //           final UniqueWeek keyWeek = newCacheEntry.key;
// //
// //           // week が keyWeek になったタスクの ID リスト（ID が古い順）
// //           final List<int> orderedIdList = newCacheEntry.value..sort();
// //           _weeklyTasksCacheHandler.moveTo(
// //             keyWeek,
// //             orderedId: orderedIdList,
// //           );
// //         }
// //       case Failure(
// //           exception: final Exception exc,
// //           methodName: final String? methodName,
// //         ):
// //         final Exception fetchExc = fetchError(methodName: methodName);
// //         notifyError(content: "$exc\n$fetchExc");
// //     }
// //   }
// //
// //   /// placeholder2 に入れられた値を反映し、更新された taskInfo を返す
// //   Future<List<WeeklyTaskUpdateParameter>> _applyPlaceholderChanges({
// //     required List<WeeklyTaskUpdateParameter> taskInfo,
// //     required Map<int, Date> valuedPlaceholder,
// //   }) async {
// //     if (valuedPlaceholder.isEmpty) return taskInfo;
// //
// //     List<WeeklyTaskUpdateParameter> updatedTaskInfo = [...taskInfo];
// //
// //     // valuedPlaceholder.keys と created.value （↓の newDTaskList ）の
// //     // リスト番号は同期する
// //     final created = await _reflectEntryInPlaceholder(valuedPlaceholder);
// //     switch (created) {
// //       case Success(value: final List<DWeeklyTask> newDTaskList):
// //         // valuedPlaceholder.keys（Iterable）と newDTaskList のリスト番号は
// //         // 同期している
// //         int linkedIndex = -1;
// //
// //         // valuedPlaceholder の key は taskInfo の index
// //         for (final targetInfoIndex in valuedPlaceholder.keys) {
// //           linkedIndex++;
// //
// //           // targetInfoIndex（valuedPlaceholder の key）を指定して taskInfo を更新
// //           updatedTaskInfo = updatedTaskInfo.copyVTaskWith(targetInfoIndex)(
// //             id: newDTaskList[linkedIndex].id,
// //           );
// //         }
// //       case Failure(
// //           exception: final Exception exc,
// //           methodName: final String? methodName,
// //         ):
// //         final Exception saveExc = saveError(methodName: methodName);
// //         notifyError(content: "$exc\n$saveExc");
// //     }
// //
// //     return updatedTaskInfo;
// //   }
// //
// //   /// placeholder2 に入れられた値を反映させる
// //   ///
// //   /// 引数（[valuedPlaceholder]）の key 順のリストが返される。
// //   Future<Result<List<EWeeklyTask>, Exception>> _reflectEntryInPlaceholder(
// //     Map<int, Date> valuedPlaceholder,
// //   )
// //   // 折りたたみ用
// //   async {
// //     if (valuedPlaceholder.isNotEmpty) {
// //       // 設置された today の数だけ新しいIDの枠を作る
// //       final Result<List<EWeeklyTask>, Exception> created =
// //           await _repository.createWeeklyTaskRecord(
// //               firstDateList: valuedPlaceholder.values.toList(),
// //           );
// //
// //       switch (created) {
// //         case Success(value: final newTasks):
// //           // 新しいIDの枠をキャッシュに反映させる
// //           for (final task in newTasks) {
// //             final DataEntry<int, DWeeklyTask> dataEntry =
// //                 (id: task.id, value: task);
// //             _weeklyTasksCacheHandler.update(key: task.week, valueMap: {
// //               // グループにおける index はわからないので負の値を指定する
// //               -1: dataEntry,
// //             });
// //           }
// //         case Failure():
// //           break;
// //       }
// //       return created;
// //     } else {
// //       return Success([]);
// //     }
// //   }
// //
// //   /// 週タスク固有のパラメータ（[WeeklyTaskUpdateParameter]）から汎用パラメータ
// //   /// （[TaskUpdateParameter]）に変換し、[SaveTaskChangesUseCase] を実行する
// //   Future<void> _saveTaskChanges(
// //     List<WeeklyTaskUpdateParameter> taskInfo,
// //   )
// //   // 折りたたみ用
// //   async {
// //     // パラメータを、 SaveTaskChangesUseCase に対応する型に変換する
// //     final List<TaskUpdateParameter> convertedInfo = taskInfo
// //         .map<TaskUpdateParameter>((parameter) => parameter.generalize())
// //         .toList();
// //
// //     // SaveTaskChangesUseCase を起動する
// //     await _saveTaskChangesUseCase.execute(taskInfo: convertedInfo);
// //   }
// // }
