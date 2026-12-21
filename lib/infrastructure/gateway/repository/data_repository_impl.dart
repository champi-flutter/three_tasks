import 'dart:async';

import 'package:custom_core_types/custom_core_types.dart';
import 'package:data_converter/data_converter.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/data_foundation/label_base/label_list.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/data_foundation/value_object/task_id_list.dart';
import 'package:three_tasks/domain/entity/e_label/e_label.dart';
import 'package:three_tasks/domain/entity/e_setting/e_page_setting.dart';
import 'package:three_tasks/domain/entity/e_task/e_task.dart';
import 'package:three_tasks/data_foundation/value_object/task_recurrence.dart';
import 'package:three_tasks/domain/entity/e_task/e_task_list.dart';
import 'package:three_tasks/infrastructure/gateway/driver_interface/cache_handler_interface/daily_tasks_cache_handler.dart';
import 'package:three_tasks/infrastructure/gateway/driver_interface/cache_handler_interface/labels_cache_handler.dart';
import 'package:three_tasks/infrastructure/gateway/driver_interface/cache_handler_interface/monthly_tasks_cache_handler.dart';
import 'package:three_tasks/infrastructure/gateway/driver_interface/cache_handler_interface/weekly_tasks_cache_handler.dart';
import 'package:three_tasks/infrastructure/gateway/driver_interface/cache_handler_interface/yearly_tasks_cache_handler.dart';
import 'package:three_tasks/infrastructure/gateway/driver_interface/data_source_interface/data_source.dart';
import 'package:three_tasks/infrastructure/gateway/dto/c_label/c_label.dart';
import 'package:three_tasks/infrastructure/gateway/dto/c_label/converter/c_to_e_label.dart';
import 'package:three_tasks/infrastructure/gateway/dto/c_label/converter/e_to_c_label.dart';
import 'package:three_tasks/infrastructure/gateway/dto/c_task/c_task.dart';
import 'package:three_tasks/infrastructure/gateway/dto/c_task/converter/to_c_task.dart';
import 'package:three_tasks/infrastructure/gateway/dto/q_label/converter/e_to_q_label.dart';
import 'package:three_tasks/infrastructure/gateway/dto/q_label/q_label.dart';
import 'package:three_tasks/infrastructure/gateway/dto/q_setting/q_page_setting.dart';
import 'package:three_tasks/infrastructure/gateway/dto/q_task/converter/e_to_q_task.dart';
import 'package:three_tasks/infrastructure/gateway/dto/q_task/converter/unload_from_q_task.dart';
import 'package:three_tasks/infrastructure/gateway/dto/q_task/q_task.dart';
import 'package:three_tasks/infrastructure/gateway/dto/q_task/q_task_list.dart';
import 'package:three_tasks/use_case/repository_interface/data_repository.dart';

class DataRepositoryImpl
    with NotificationFromGateway
    implements DataRepository {
  // todo コンストラクタ
  DataRepositoryImpl({
    required DataSource dataSource,
    required NotificationService notificationService,
    required LabelsCacheHandler labelsCacheHandler,
    required DailyTasksCacheHandler dailyTasksCacheHandler,
    required WeeklyTasksCacheHandler weeklyTasksCacheHandler,
    required MonthlyTasksCacheHandler monthlyTasksCacheHandler,
    required YearlyTasksCacheHandler yearlyTasksCacheHandler,
  })  : _labelsCacheHandler = labelsCacheHandler,
        _dailyTasksCacheHandler = dailyTasksCacheHandler,
        _weeklyTasksCacheHandler = weeklyTasksCacheHandler,
        _monthlyTasksCacheHandler = monthlyTasksCacheHandler,
        _yearlyTasksCacheHandler = yearlyTasksCacheHandler,
        _dataSource = dataSource,
        notificationService = notificationService;

  // todo 依存先
  /// [DataSource] の呼び出し口
  final DataSource _dataSource;

  /// ラベルのキャッシュハンドラの呼び出し口
  final LabelsCacheHandler _labelsCacheHandler;

  /// 日単位タスクのキャッシュハンドラの呼び出し口
  final DailyTasksCacheHandler _dailyTasksCacheHandler;

  /// 週単位タスクのキャッシュハンドラの呼び出し口
  final WeeklyTasksCacheHandler _weeklyTasksCacheHandler;

  /// 月単位タスクのキャッシュハンドラの呼び出し口
  final MonthlyTasksCacheHandler _monthlyTasksCacheHandler;

  /// 年単位タスクのキャッシュハンドラの呼び出し口
  final YearlyTasksCacheHandler _yearlyTasksCacheHandler;

  /// 通知機能の呼び出し口
  @override
  final NotificationService notificationService;

  // todo フェッチ
  /// ラベルデータをフェッチするメソッド
  @override
  Future<Result<LabelList<ELabel>, Exception>> fetchLabel() async {
    try {
      // キャッシュがあるかどうかを確認する
      final List<CLabel>? cache = _labelsCacheHandler.getLabelList();
      // キャッシュがあった場合、空の Map で update を呼ぶ
      if (cache != null) {
        // キャッシュ用 DTO の情報をエンティティに格納し、固定長リストに変換する
        final LabelList<ELabel> eLabelList = cache
            .map<ELabel>(CToELabel.toELabel)
            .toListAs(LabelList<ELabel>.fromIterable);
        return Success(eLabelList);
      }
      // キャッシュがなかった場合、データソースから取得する
      else {
        final Result<List<QLabel>, Exception> result =
            await _dataSource.getAllLabels();
        switch (result) {
          // region
          case Success(value: final List<QLabel> successList):
            final List<CLabel> newCLabelList = [];
            final List<ELabel> newELabelList = [];
            for (final QLabel qLabel in successList) {
              // 各単位のタスクのIDリストデータを List<int> に変換する
              final dailyIdListData = qLabel.dailyId32Blob.toIntList();
              final weeklyIdListData = qLabel.weeklyId32Blob.toIntList();
              final monthlyIdListData = qLabel.monthlyId32Blob.toIntList();
              final yearlyIdListData = qLabel.yearlyId32Blob.toIntList();
              // リストデータを immutable のリストクラスに格納して渡す
              final CLabel cLabel = CLabel(
                title: qLabel.title,
                labelId: qLabel.labelId,
                dailyIdList: TaskIdList(dailyIdListData),
                weeklyIdList: TaskIdList(weeklyIdListData),
                monthlyIdList: TaskIdList(monthlyIdListData),
                yearlyIdList: TaskIdList(yearlyIdListData),
              );
              // リストデータを immutable のリストクラスに格納して渡す
              final ELabel eLabel = ELabel(
                title: qLabel.title,
                labelId: qLabel.labelId,
                dailyIdList: TaskIdList(dailyIdListData),
                weeklyIdList: TaskIdList(weeklyIdListData),
                monthlyIdList: TaskIdList(monthlyIdListData),
                yearlyIdList: TaskIdList(yearlyIdListData),
              );
              newCLabelList.add(cLabel);
              newELabelList.add(eLabel);
            }
            // キャッシュハンドラにデータを渡す
            await _labelsCacheHandler.updateLabelList(newCLabelList);
            return Success(
              newELabelList.toListAs(LabelList<ELabel>.fromIterable),
            );
          case Failure(
              exception: final Exception exc,
              methodName: final String? methodName,
            ):
            final Exception queryExc = queryError(methodName: methodName);
            throw Exception("$exc\n$queryExc");
          // endregion
        }
      }
    } catch (e, st) {
      return Failure(Exception("$e\n$st"), methodName: "fetchLabel");
    }
  }

  /// 日単位タスクフェッチメソッド
  ///  - [DailyTasksCacheHandler] にすでにキャッシュされている分を確認する
  ///  - キャッシュにない分のデータを [DataSource] から取得する
  ///  - 取得した分のデータを加えたキャッシュを更新する
  ///
  @override
  Future<Result<void, Exception>> fetchDailyTasks({
    required Date targetDate,
  })
  // 折りたたみ用
  async {
    try {
      // targetDate のデータがキャッシュに存在するかどうかを取得する
      final bool isCached = _dailyTasksCacheHandler.containsKey(targetDate);

      // キャッシュに存在する場合、その状態で output を呼び出す
      if (isCached) {
        await _dailyTasksCacheHandler.outputCurrentCache();
        return Success(null);
      }
      // そうでない場合
      else {
        // 日付を指定して日単位タスクをフェッチ
        final Result<QTaskList<QDailyTask>, Exception> result =
            await _dataSource.getDailyTasksByDate(
          targetDateInt: targetDate.toIntIdentifier(),
        );

        // 取得した分のデータを加えたキャッシュを更新する
        switch (result) {
          // region
          case Success(
              value: final QTaskList<QDailyTask> resultList,
              methodName: final String? methodName,
            ):
            // DailyTasksCacheHandler.update の valueMap に当てはめる Map
            final Map<int, DataEntry<int, CDailyTask>> valueMap = {};

            // データがまだなかった場合（キャッシュにもDBにもデータがなかった場合）
            if (resultList.isEmpty) {
              // 新しい日付の枠（空のタスク）を作って、受け取る
              final Result<TaskList<QDailyTask>, Exception> newDateData =
                  await _createDailyTaskRecord(targetDate: targetDate);

              // 正常にフェッチできた場合、新しい日付の枠に作った空のタスクをストリームに流す
              switch (newDateData) {
                // region
                case Success(
                    value: final TaskList<QDailyTask> newDateRecord,
                  ):
                  // valueMap に 3 つの枠の情報を組み込む
                  for (final qTaskEntry in newDateRecord) {
                    final int index = qTaskEntry.index;
                    final targetQTask = qTaskEntry.value;
                    // List<QDailyTask> を DataEntry<int, CDailyTask> に変換する
                    valueMap[index] = DataEntry<int, CDailyTask>(
                      id: targetQTask.id,
                      value: CDailyTask(
                        title: targetQTask.title,
                        date: targetQTask.dateInt.toDate(),
                        id: targetQTask.id,
                        isChecked: targetQTask.isChecked,
                        labelId: targetQTask.labelId,
                        review: targetQTask.review,
                      ),
                    );
                  }
                case Failure(
                    exception: final Exception exc,
                  ):
                  throw exc;
                // endregion
              }
            }
            // データソースにあったデータをキャッシュする
            else {
              // 要素数が 3 以外の場合はエラー
              if (resultList.length != 3) {
                final Exception queryExc = queryError(methodName: methodName);
                throw Exception(
                  "$queryExc\nデータの数が不適当です。（resultList.length = ${resultList.length}）",
                );
              }
              // 要素数が 3 であることを確認したら
              else {
                // valueMap に 3 つのタスクの情報を組み込む
                for (int i = 0; i < 3; i++) {
                  // null でない要素が 3 つあることが確認済み
                  final targetQTask = resultList[i]!;
                  // List<QDailyTask> を DataEntry<int, EDailyTask> に変換
                  // する拡張メソッドを用いる
                  valueMap[i] = DataEntry<int, CDailyTask>(
                    id: targetQTask.id,
                    value: CDailyTask(
                      title: targetQTask.title,
                      date: targetQTask.dateInt.toDate(),
                      id: targetQTask.id,
                      isChecked: targetQTask.isChecked,
                      labelId: targetQTask.labelId,
                      review: targetQTask.review,
                    ),
                  );
                }
              }
            }
            if (valueMap.isNotEmpty) {
              // キャッシュを更新する
              await _dailyTasksCacheHandler.update(
                key: targetDate,
                valueMap: valueMap,
              );
              return Success(null);
            } else {
              throw StateError(
                "[DataRepository.fetchDailyTasks] valueMap に情報が組み込まれていません。",
              );
            }
          case Failure(
              exception: final Exception exc,
              methodName: final String? methodName,
            ):
            final Exception queryExc = queryError(methodName: methodName);
            throw Exception("$exc\n$queryExc");
          // endregion
        }
      }
    } catch (e, st) {
      return Failure(Exception("$e\n$st"), methodName: "fetchDailyTasks");
    }
  }

  /// 週単位タスクフェッチメソッド
  ///  - [WeeklyTasksCacheHandler] にすでにキャッシュされている分を確認する
  ///  - キャッシュにない分のデータを [DataSource] から取得する
  ///  - 取得した分のデータを加えたキャッシュを更新する
  ///
  @override
  Future<Result<void, Exception>> fetchWeeklyTasks({
    required Date targetDate,
  })
  // 折りたたみ用
  async {
    try {
      // すでにキャッシュされている週を取得する
      final List<UniqueWeek> cachedWeeks =
          _weeklyTasksCacheHandler.getCachedWeeks(
        targetDate,
      );
      // キャッシュ済みの週のリストを、指定日と対象週の開始日との差分のリストに変換する
      final List<int> exclusionDiffs = cachedWeeks
          .map<int>(
              (week) => targetDate.difference(week.firstDateOfWeek).inDays)
          .toList();

      // キャッシュにない分の週単位タスクをデータソースから取得する
      final Result<QTaskList<QWeeklyTask>, Exception> result =
          await _dataSource.getWeeklyTasksByDate(
        targetDate: targetDate,
        exclusionDiffs: exclusionDiffs,
      );

      // 取得した分のデータを加えたキャッシュを更新する
      switch (result) {
        // region
        case Success(value: final QTaskList<QWeeklyTask> successList):
          // キャッシュハンドラに渡す Map （UniqueWeek に対応する DataEntry を格納する）
          final Map<UniqueWeek, List<DataEntry<int, CWeeklyTask>>> updateMap =
              {};
          // // あとで DataEntry にする値の組み合わせ
          //   final Map<UniqueWeek, List<CWeeklyTask>> dataEntryMap = {};
          // 要求した日付のうち、データがDBにあった分をキャッシュする
          for (final QWeeklyTask qTask in successList) {
            // 対象の UniqueWeek を取得する
            final UniqueWeek uniqueWeek = UniqueWeek.fromDate(
              currentDate: qTask.firstDateInt.toDate(),
              firstDate: qTask.firstDateInt.toDate(),
            );
            // QWeeklyTask から値を取り出して DataEntry（ID と CTask のセット）
            // に組み込む
            final DataEntry<int, CWeeklyTask> dataEntry = DataEntry(
              id: qTask.id,
              value: CWeeklyTask(
                title: qTask.title,
                week: UnloadFromQTask.uniqueWeek(qTask),
                id: qTask.id,
                isChecked: qTask.isChecked,
                labelId: qTask.labelId,
                review: qTask.review,
              ),
            );
            // キャッシュハンドラに渡す Map に上の DataEntry を追加する
            updateMap.addNullable(key: uniqueWeek, value: dataEntry);
          }
          // 対象 UniqueWeek に
          // （for 文の入れ子になっているが、対象 UniqueWeek が数個、それぞれの値が最大で
          // 3つなので実質的な計算量は少なめ）
          for (final updateEntry in updateMap.entries) {
            final UniqueWeek updateKey = updateEntry.key;
            final updateDataEntryList = updateEntry.value;
            // _weeklyTasksCacheHandler.update の valueMap に入れる Map
            final Map<int, DataEntry<int, CWeeklyTask>> valueMap = {};
            // 探索するリストの要素を追加する valueMap の key
            // （キャッシュのグループにおける index）
            // グループにおける index はわからないので負の値を指定する
            int invertIndex = 0;
            for (final updateDataEntry in updateDataEntryList) {
              valueMap[invertIndex] = updateDataEntry;
              invertIndex--;
            }
            _weeklyTasksCacheHandler.update(key: updateKey, valueMap: valueMap);
          }
          return Success(null);
        case Failure(
            exception: final Exception exc,
            methodName: final String? methodName,
          ):
          throw queryError(details: "$exc", methodName: methodName);
        // endregion
      }
    } catch (e, st) {
      return Failure(Exception("$e\n$st"), methodName: "fetchWeeklyTasks");
    }
  }

  /// 指定月の月単位タスクをフェッチするメソッド
  @override
  Future<Result<void, Exception>> fetchMonthlyTasks({
    required Month targetMonth,
  })
  // 折りたたみ用
  async {
    try {
      // targetMonth のデータがキャッシュに存在するかどうかを取得する
      final bool isCached = _monthlyTasksCacheHandler.containsKey(targetMonth);

      // キャッシュに存在する場合、その状態で output を呼び出す
      if (isCached) {
        await _monthlyTasksCacheHandler.outputCurrentCache();
        return Success(null);
      }
      // そうでない場合
      else {
        // 月を指定して月単位タスクをフェッチ
        final Result<QTaskList<QMonthlyTask>, Exception> result =
            await _dataSource.getMonthlyTasks(
          targetMonthInt: targetMonth.toIntIdentifier(),
        );

        // 取得した分のデータを加えたキャッシュを更新する
        switch (result) {
          // region
          case Success(
              value: final QTaskList<QMonthlyTask> resultList,
              methodName: final String? methodName,
            ):
            // MonthlyTasksCacheHandler.update の valueMap に当てはめる Map
            final Map<int, DataEntry<int, CMonthlyTask>> valueMap = {};

            // データがまだなかった場合（キャッシュにもDBにもデータがなかった場合）
            if (resultList.isEmpty) {
              // 新しい日付の枠（空のタスク）を作って、受け取る
              final Result<TaskList<QMonthlyTask>, Exception> newDateData =
                  await _createMonthlyTaskRecord(targetMonth: targetMonth);

              // 正常にフェッチできた場合、新しい日付の枠に作った空のタスクをストリームに流す
              switch (newDateData) {
                // region
                case Success(
                    value: final TaskList<QMonthlyTask> newDateRecord,
                  ):
                  // valueMap に 3 つの枠の情報を組み込む
                  for (final qTaskEntry in newDateRecord) {
                    final int index = qTaskEntry.index;
                    final targetQTask = qTaskEntry.value;
                    // List<QMonthlyTask> を DataEntry<int, CMonthlyTask> に変換する
                    valueMap[index] = DataEntry<int, CMonthlyTask>(
                      id: targetQTask.id,
                      value: CMonthlyTask(
                        title: targetQTask.title,
                        month: targetQTask.monthInt.toMonth(),
                        id: targetQTask.id,
                        isChecked: targetQTask.isChecked,
                        labelId: targetQTask.labelId,
                        review: targetQTask.review,
                      ),
                    );
                  }
                case Failure(
                    exception: final Exception exc,
                  ):
                  throw exc;
                // endregion
              }
            }
            // データソースにあったデータをキャッシュする
            else {
              // 要素数が 3 以外の場合はエラー
              if (resultList.length != 3) {
                final Exception queryExc = queryError(methodName: methodName);
                throw Exception(
                  "$queryExc\nデータの数が不適当です。（resultList.length = ${resultList.length}）",
                );
              }
              // 要素数が 3 であることを確認したら
              else {
                // valueMap に 3 つのタスクの情報を組み込む
                for (int i = 0; i < 3; i++) {
                  final targetQTask = resultList[i];
                  // List<QMonthlyTask> を DataEntry<int, EMonthlyTask> に変換
                  // する拡張メソッドを用いる
                  valueMap[i] = DataEntry<int, CMonthlyTask>(
                    id: targetQTask.id,
                    value: CMonthlyTask(
                      title: targetQTask.title,
                      month: targetQTask.monthInt.toMonth(),
                      id: targetQTask.id,
                      isChecked: targetQTask.isChecked,
                      labelId: targetQTask.labelId,
                      review: targetQTask.review,
                    ),
                  );
                }
              }
            }
            if (valueMap.isNotEmpty) {
              // キャッシュを更新する
              await _monthlyTasksCacheHandler.update(
                key: targetMonth,
                valueMap: valueMap,
              );
              return Success(null);
            } else {
              throw StateError(
                "valueMap に情報が組み込まれていません。（DataRepository.fetchMonthlyTasks）",
              );
            }
          case Failure(
              exception: final Exception exc,
              methodName: final String? methodName,
            ):
            final Exception queryExc = queryError(methodName: methodName);
            throw Exception("$exc\n$queryExc");
          // endregion
        }
      }
    } catch (e, st) {
      return Failure(Exception("$e\n$st"), methodName: "fetchMonthlyTasks");
    }
  }

  /// 指定年の月単位タスクをフェッチするメソッド
  @override
  Future<Result<void, Exception>> fetchYearlyTasks({
    required int targetYear,
  })
  // 折りたたみ用
  async {
    try {
      // targetYear のデータがキャッシュに存在するかどうかを取得する
      final bool isCached = _yearlyTasksCacheHandler.containsKey(targetYear);

      // キャッシュに存在する場合、その状態で output を呼び出す
      if (isCached) {
        await _yearlyTasksCacheHandler.outputCurrentCache();
        return Success(null);
      }
      // そうでない場合
      else {
        // 月を指定して年単位タスクをフェッチ
        final Result<QTaskList<QYearlyTask>, Exception> result =
            await _dataSource.getYearlyTasks(
          targetYear: targetYear,
        );

        // 取得した分のデータを加えたキャッシュを更新する
        switch (result) {
          // region
          case Success(
              value: final QTaskList<QYearlyTask> resultList,
              methodName: final String? methodName,
            ):
            // YearlyTasksCacheHandler.update の valueMap に当てはめる Map
            final Map<int, DataEntry<int, CYearlyTask>> valueMap = {};

            // データがまだなかった場合（キャッシュにもDBにもデータがなかった場合）
            if (resultList.isEmpty) {
              // 新しい日付の枠（空のタスク）を作って、受け取る
              final Result<TaskList<QYearlyTask>, Exception> newDateData =
                  await _createYearlyTaskRecord(targetYear: targetYear);

              // 正常にフェッチできた場合、新しい日付の枠に作った空のタスクをストリームに流す
              switch (newDateData) {
                // region
                case Success(
                    value: final TaskList<QYearlyTask> newDateRecord,
                  ):
                  // valueMap に 3 つの枠の情報を組み込む
                  for (final qTaskEntry in newDateRecord) {
                    final int index = qTaskEntry.index;
                    final targetQTask = qTaskEntry.value;
                    // List<QYearlyTask> を DataEntry<int, CYearlyTask> に変換する
                    valueMap[index] = DataEntry<int, CYearlyTask>(
                      id: targetQTask.id,
                      value: CYearlyTask(
                        title: targetQTask.title,
                        year: targetQTask.year,
                        id: targetQTask.id,
                        isChecked: targetQTask.isChecked,
                        labelId: targetQTask.labelId,
                        review: targetQTask.review,
                      ),
                    );
                  }
                case Failure(
                    exception: final Exception exc,
                  ):
                  throw exc;
                // endregion
              }
            }
            // データソースにあったデータをキャッシュする
            else {
              // 要素数が 3 以外の場合はエラー
              if (resultList.length != 3) {
                final Exception queryExc = queryError(methodName: methodName);
                throw Exception(
                  "$queryExc\nデータの数が不適当です。（resultList.length = ${resultList.length}）",
                );
              }
              // 要素数が 3 であることを確認したら
              else {
                // valueMap に 3 つのタスクの情報を組み込む
                for (int i = 0; i < 3; i++) {
                  final targetQTask = resultList[i];
                  // List<QYearlyTask> を DataEntry<int, EYearlyTask> に変換
                  // する拡張メソッドを用いる
                  valueMap[i] = DataEntry<int, CYearlyTask>(
                    id: targetQTask.id,
                    value: CYearlyTask(
                      title: targetQTask.title,
                      year: targetQTask.year,
                      id: targetQTask.id,
                      isChecked: targetQTask.isChecked,
                      labelId: targetQTask.labelId,
                      review: targetQTask.review,
                    ),
                  );
                }
              }
            }
            if (valueMap.isNotEmpty) {
              // キャッシュを更新する
              await _yearlyTasksCacheHandler.update(
                key: targetYear,
                valueMap: valueMap,
              );
              return Success(null);
            } else {
              throw StateError(
                "valueMap に情報が組み込まれていません。（DataRepository.fetchYearlyTasks）",
              );
            }
          case Failure(
              exception: final Exception exc,
              methodName: final String? methodName,
            ):
            final Exception queryExc = queryError(methodName: methodName);
            throw Exception("$exc\n$queryExc");
          // endregion
        }
      }
    } catch (e, st) {
      return Failure(Exception("$e\n$st"), methodName: "fetchYearlyTasks");
    }
  }

  /// 各種設定値をフェッチする
  @override
  Future<Result<ESettingsMap, Exception>> fetchSettings() async {
    final Result<QSettingsMap, Exception> result =
        await _dataSource.getSettings();
    switch (result) {
      // region
      case Success(value: final QSettingsMap resultMap):
        // 返すデータの枠を用意する
        final Map<int, EPageSetting> returningMap = {};
        // 受け取ったデータを探索し、 returningMap に当てはめていく
        for (final qEntry in resultMap.entries) {
          final int pageId = qEntry.key;
          final QPageSetting qPageSetting = qEntry.value;
          returningMap[pageId] = EPageSetting(
            pageIndex: pageId,
            primaryAutoSaves: qPageSetting.primaryAutoSaves,
            reviewAutoSaves: qPageSetting.reviewAutoSaves,
          );
        }
        // 返す形に変換する
        final ESettingsMap eSettingsMap = ESettingsMap.fromMapCopy(
          returningMap,
        );
        return Success(eSettingsMap);
      case Failure(
          exception: final Exception exc,
          methodName: final String? methodName,
        ):
        throw queryError(details: "$exc", methodName: methodName);
      // endregion
    }
  }

  // /// 週単位タスクフェッチメソッド
  // ///
  // /// DB からデータを取得して、ストリームに流す。
  // ///
  // /// 基本はキャッシュを参照するが、参照したい日付（[firstDateList]）がキャッシュにない場合
  // /// にこのメソッドを呼び出す。
  // @override
  // Future<Result<void, Exception>> fetchWeeklyTaskList({
  //   required List<Date> firstDateList,
  // })
  // // 折りたたみ用
  // async {
  //   // 日付を指定して週単位タスクをフェッチ
  //   final Result<List<DWeeklyTask>, Exception> result =
  //       await _dataSource.getWeeklyTasksByDate(firstDateList: firstDateList);
  //
  //   switch (result) {
  //     case Success(value: final List<DWeeklyTask> resultValue):
  //       // ストリームにデータを流す（週タスクは空を許容）
  //       _streamNewWeeklyTasks(resultValue);
  //
  //     // エラーハンドリング
  //     case Failure(
  //         exception: final Exception error,
  //         methodName: final String? methodName
  //       ):
  //       _notifyQueryError(error: error, methodName: methodName);
  //   }
  //   return result;
  // }

  // todo 書き換え

  /// 日単位タスクの新しい日付の枠を作成するメソッド
  Future<Result<TaskList<QDailyTask>, Exception>> _createDailyTaskRecord({
    required Date targetDate,
  })
  // 折りたたみ用
  async {
    // データソースに新しい日付の枠（レコード）の作成を要求する
    final Result<TaskList<QDailyTask>, Exception> result =
        await _dataSource.createDailyTaskRecord(
      targetDateInt: targetDate.toIntIdentifier(),
    );

    switch (result) {
      case Success():
        return result;
      case Failure(
          exception: final Exception error,
          methodName: final String? methodName
        ):
        return Failure(
          queryError(details: "$error", methodName: methodName),
          methodName: "createDailyTaskRecord",
        );
    }
  }

  /// 月単位タスクの新しい日付の枠を作成するメソッド
  Future<Result<TaskList<QMonthlyTask>, Exception>> _createMonthlyTaskRecord({
    required Month targetMonth,
  })
  // 折りたたみ用
  async {
    // データソースに新しい月の枠（レコード）の作成を要求する
    final Result<TaskList<QMonthlyTask>, Exception> result =
        await _dataSource.createMonthlyTaskRecord(
      targetMonthInt: targetMonth.toIntIdentifier(),
    );

    switch (result) {
      case Success():
        return result;
      case Failure(
          exception: final Exception error,
          methodName: final String? methodName
        ):
        return Failure(
          queryError(details: "$error", methodName: methodName),
          methodName: "createMonthlyTaskRecord",
        );
    }
  }

  /// 年単位タスクの新しい日付の枠を作成するメソッド
  Future<Result<TaskList<QYearlyTask>, Exception>> _createYearlyTaskRecord({
    required int targetYear,
  })
  // 折りたたみ用
  async {
    // データソースに新しい月の枠（レコード）の作成を要求する
    final Result<TaskList<QYearlyTask>, Exception> result =
        await _dataSource.createYearlyTaskRecord(
      targetYear: targetYear,
    );

    switch (result) {
      case Success():
        return result;
      case Failure(
          exception: final Exception error,
          methodName: final String? methodName
        ):
        return Failure(
          queryError(details: "$error", methodName: methodName),
          methodName: "createYearlyTaskRecord",
        );
    }
  }

  /// タスク情報変更保存メソッド
  @override
  Future<Result<void, Exception>> saveTaskChanges({
    required ETaskListSnapshot updatingETaskList,
  })
  // 折りたたみ用
  {
    final ETaskList unfreezedETaskList = updatingETaskList.data;
    return _saveTaskChangesImpl(updatingETaskList: unfreezedETaskList);
  }

  Future<Result<void, Exception>> _saveTaskChangesImpl({
    required ETaskList updatingETaskList,
  })
  // 折りたたみ用
  async {
    // Entity のリストを保存用 DTO のリストに変換する
    final listOfETask = updatingETaskList.toValueList(growable: false);

    final QueryTaskList queryTaskList = switch (listOfETask) {
      List<EDailyTask>() => listOfETask.toQueryTaskList(),
      List<EWeeklyTask>() => listOfETask.toQueryTaskList(),
      List<EMonthlyTask>() => listOfETask.toQueryTaskList(),
      List<EYearlyTask>() => listOfETask.toQueryTaskList(),
      _ => throw ArgumentError(
          "[DataRepository.saveTaskChanges] リスト要素の型が不正です"
          "\n（${listOfETask.runtimeType}）",
        ),
    };
    // データソースに保存する
    final Result<void, Exception> result =
        await _dataSource.saveTaskListChanges(
      // TaskList から普通の List に変換してから渡す
      newTaskList: queryTaskList.pass(),
    );
    // 保存が成功した場合に、キャッシュを更新する
    switch (result) {
      case Success():
        // 反映完了まで await
        await _cacheChanges(updatingETaskList);
        return Success(null);
      case Failure(
          exception: final Exception exc,
          methodName: final String? methodName,
        ):
        final Exception queryExc = queryError(methodName: methodName);
        return Failure(Exception("$exc\n$queryExc"));
    }
  }

  /// 週タスク固有の情報変更保存メソッド
  ///
  /// `ListEntry<EWeeklyTask>` の可変長リストを渡す
  @override
  Future<Result<void, Exception>> saveWeeklyTaskChanges({
    required WeeklyTaskList<EWeeklyTask> updatingETaskList,
  })
  // 折りたたみ用
  async {
    // placeholder2 に値が入った場合は、新しくレコードを追加する
    final applied = await _applyPlaceholder2(
      eTaskList: updatingETaskList,
    );
    switch (applied) {
      // region
      case Success(value: final WeeklyTaskList<EWeeklyTask> adaptedETaskList):
        // 適応後の Entity のリストを保存用 DTO のリストに変換する
        final List<QWeeklyTask> qTaskList = adaptedETaskList
            .map<QWeeklyTask>(
                (taskEntry) => EToQTask.toQWeeklyTask(taskEntry.value))
            .toList();
        // データソースに保存する
        final Result<void, Exception> result =
            await _dataSource.saveTaskChanges(
          // TaskList から普通の List に変換してから渡す
          newTaskList: qTaskList,
        );
        // 保存が成功した場合に、キャッシュを更新する
        switch (result) {
          case Success():
            // 反映完了まで await
            await _cacheChanges(updatingETaskList);
            return Success(null);
          case Failure(
              exception: final Exception exc,
              methodName: final String? methodName,
            ):
            final Exception queryExc = queryError(methodName: methodName);
            return Failure(Exception("$exc\n$queryExc"));
        }
      case Failure(
          exception: final Exception exc,
        ):
        return Failure(Exception("$exc"));
      // endregion
    }
  }

  /// placeholder2 に入れられた値を反映し、更新されたタスクリストを返す
  Future<Result<WeeklyTaskList<EWeeklyTask>, Exception>> _applyPlaceholder2({
    required WeeklyTaskList<EWeeklyTask> eTaskList,
  })
  // 折りたたみ用
  async {
    // 引数に渡されたリストが変更しないように、コピーを用意する
    final WeeklyTaskList<EWeeklyTask> returningList = eTaskList.deepCopy(
      copyBuilder: (EWeeklyTask task) => task.copy(),
    );
    // 値が入れられた placeholder2 を抽出する
    final List<ListEntry<EWeeklyTask>> valuedPlaceholders =
        returningList.where((eTask) => eTask.value.isPlaceholder2).toList();
    // placeholder2 に値が入れられていなかった場合は、早期リターン
    if (valuedPlaceholders.isEmpty) {
      return Success(returningList);
    }

    // //　オリジナルをコピーして、返すリストの新しい枠を生成する
    // final WeeklyTaskList<EWeeklyTask> updatingTaskList = eTaskList.deepCopy;

    // valuedPlaceholder.keys と created.value （↓の newDTaskList ）の
    // リスト番号は同期する
    final Result<Map<int, int>, Exception> createdMap =
        await _createIdWithPlaceholder2(
      valuedPlaceholders,
    );
    switch (createdMap) {
      case Success(value: final Map<int, int> successMap):
        for (final entry in successMap.entries) {
          final int index = entry.key;
          final int createdId = entry.value;
          final originalETask = returningList[index].value;
          // ListEntry<EWeeklyTask> の value を変更する
          returningList.setAt(
            index,
            originalETask.identifyPlaceholder2As(createdId),
          );
        }
        return Success(returningList);
      case Failure(
          exception: final Exception exc,
        ):
        return Failure(Exception("$exc"));
    }
  }

  /// 週単位タスクの新しい枠を作成するメソッド
  ///
  /// [WeeklyTaskList] における index と、生成した ID の Map （`Map<int, int>`）
  /// を返す。
  Future<Result<Map<int, int>, Exception>> _createIdWithPlaceholder2(
    List<ListEntry<EWeeklyTask>> valuedPlaceholders,
  )
  // 折りたたみ用
  async {
    if (valuedPlaceholders.isNotEmpty) {
      final List<int> indexList =
          valuedPlaceholders.map((entry) => entry.index).toList();

      final Result<Map<int, int>, Exception> created =
          await _dataSource.createWeeklyTaskRecord(indexList: indexList);

      switch (created) {
        // region
        case Success(value: final successMap):
          return Success(successMap);
        case Failure(
            exception: final Exception exc,
            methodName: final String? methodName,
          ):
          final Exception queryExc = queryError(methodName: methodName);
          return Failure(Exception("$exc\n$queryExc"));
        // endregion
      }
    } else {
      return Success({});
    }
  }

  /// 変更をキャッシュするプライベートメソッド
  ///
  /// [parameterList] のインデックスに対応した場所にキャッシュされる。
  ///
  /// 変更の反映の完了まで await する。
  Future<void> _cacheChanges(ETaskListSnapshot updatingETaskList) {
    final ETaskList unfreezedETaskList = updatingETaskList.data;
    return _cacheChangesImpl(unfreezedETaskList);
  }

  /// 変更をキャッシュするプライベートメソッド
  ///
  /// [parameterList] のインデックスに対応した場所にキャッシュされる。
  ///
  /// 変更の反映の完了まで await する。
  Future<void> _cacheChangesImpl(ETaskList updatingETaskList) async {
    switch (updatingETaskList) {
      // region switch
      case ETaskList<EDailyTask> dailyETaskList:
        // Date と日単位タスクリストデータ（ID と紐づけたタスクの情報）との Map
        final Map<Date, ValueMap<int, CDailyTask>> dailyResultMap = {};
        // ETaskList の各タスクの情報を dailyResultMap に当てはめる
        for (final newETaskEntry in dailyETaskList.toEntryList()) {
          // タスク情報を取得する
          final EDailyTask targetETask = newETaskEntry.value;
          final int targetId = targetETask.id;
          final Date targetDate = targetETask.date;
          // 対象日付の key のリストに ID と紐づけた日単位タスクの情報を追加する
          dailyResultMap
              .putIfAbsent(targetDate, () => ValueMap<int, CDailyTask>.init())
              .add((id: targetId, value: EToCTask.toCDailyTask(targetETask)));
        }
        // すべての情報を dailyResultMap に組み込んでから、キャッシュハンドラの更新を呼び出す
        await _dailyTasksCacheHandler.updateByMap(
          updateInfo: dailyResultMap,
        );

      case ETaskList<EWeeklyTask> weeklyETaskList:
      case ETaskList<EMonthlyTask> monthlyETaskList:
      case ETaskList<EYearlyTask> yearlyETaskList:
      // endregion switch
    }
    //
    // // UniqueWeek と週単位タスクリストデータ（配置と DataEntry との Map ）との Map
    // final Map<UniqueWeek, Map<int, DataEntry<int, CWeeklyTask>>>
    // weeklyResultMap = {};
    //
    // // Month と月単位タスクリストデータ（配置と DataEntry との Map ）との Map
    // final Map<Month, Map<int, DataEntry<int, CMonthlyTask>>> monthlyResultMap =
    // {};
    //
    // // int（年） と年単位タスクリストデータ（配置と DataEntry との Map ）との Map
    // final Map<int, Map<int, DataEntry<int, CYearlyTask>>> yearlyResultMap = {};
    //
    // for (final newETaskEntry in updatingETaskList.toEntryList()) {
    //   // このタスクのインデックス（配置）
    //   final int index = newETaskEntry.index;
    //   // タスク本体
    //   final ETask newETask = newETaskEntry.value;
    //   switch (newETask) {
    //     case EDailyTask(id: final int newId, date: final Date newEDate):
    //       final DataEntry<int, CDailyTask> dataEntry = DataEntry(
    //         id: newId,
    //         // エンティティをキャッシュ用 DTO に変換して格納する
    //         value: EToCTask.toCDailyTask(newETask),
    //       );
    //       // 対象日付の key のリストに index と 日単位タスク の組み合わせを追加する
    //       dailyResultMap.addNullable(
    //         key: newEDate,
    //         subKey: index, // 配置を指定
    //         value: dataEntry,
    //       );
    //     case EWeeklyTask(id: final int newId, week: final UniqueWeek newEWeek):
    //       final DataEntry<int, CWeeklyTask> dataEntry = DataEntry(
    //         id: newId,
    //         // エンティティをキャッシュ用 DTO に変換して格納する
    //         value: EToCTask.toCWeeklyTask(newETask),
    //       );
    //       // 対象日付の key のリストに index と 週単位タスク の組み合わせを追加する
    //       weeklyResultMap.addNullable(
    //         key: newEWeek,
    //         subKey: index,
    //         value: dataEntry,
    //       );
    //     case EMonthlyTask(id: final int newId, month: final Month newEMonth):
    //       final DataEntry<int, CMonthlyTask> dataEntry = DataEntry(
    //         id: newId,
    //         // エンティティをキャッシュ用 DTO に変換して格納する
    //         value: EToCTask.toCMonthlyTask(newETask),
    //       );
    //       // 対象日付の key のリストに index と 月単位タスク の組み合わせを追加する
    //       monthlyResultMap.addNullable(
    //         key: newEMonth,
    //         subKey: index, // 配置を指定
    //         value: dataEntry,
    //       );
    //     case EYearlyTask(id: final int newId, year: final int newEYear):
    //       final DataEntry<int, CYearlyTask> dataEntry = DataEntry(
    //         id: newId,
    //         // エンティティをキャッシュ用 DTO に変換して格納する
    //         value: EToCTask.toCYearlyTask(newETask),
    //       );
    //       // 対象日付の key のリストに index と 年単位タスク の組み合わせを追加する
    //       yearlyResultMap.addNullable(
    //         key: newEYear,
    //         subKey: index, // 配置を指定
    //         value: dataEntry,
    //       );
    //   }
    // }
    // // 日単位の分があればキャッシュを更新
    // if (dailyResultMap.isNotEmpty) {
    //   // key は通常1つのみ
    //   for (final entry in dailyResultMap.entries) {
    //     // 反映まで await
    //     await _dailyTasksCacheHandler.update(
    //       key: entry.key,
    //       valueMap: entry.value,
    //     );
    //   }
    // }
    // // 週単位の分があればキャッシュを更新
    // if (weeklyResultMap.isNotEmpty) {
    //   // key は通常1つのみ
    //   for (final entry in weeklyResultMap.entries) {
    //     // 週を key にして更新する（反映まで await）
    //     await _weeklyTasksCacheHandler.update(
    //       key: entry.key,
    //       valueMap: entry.value,
    //     );
    //   }
    // }
    // // 月単位の分があればキャッシュを更新
    // if (monthlyResultMap.isNotEmpty) {
    //   // key は通常1つのみ
    //   for (final entry in monthlyResultMap.entries) {
    //     // 反映まで await
    //     await _monthlyTasksCacheHandler.update(
    //       key: entry.key,
    //       valueMap: entry.value,
    //     );
    //   }
    // }
    // // 年単位の分があればキャッシュを更新
    // if (yearlyResultMap.isNotEmpty) {
    //   // key は通常1つのみ
    //   for (final entry in yearlyResultMap.entries) {
    //     // 反映まで await
    //     await _yearlyTasksCacheHandler.update(
    //       key: entry.key,
    //       valueMap: entry.value,
    //     );
    //   }
    // }
  }

  /// 週単位タスクの firstDate を書き換えるメソッド
  @override
  Future<Result<void, Exception>> updateWeeklyTasksFirstDate({
    required Map<int, Date> idFirstDateMap,
  })
  // 折りたたみ用
  async {
    final Result<void, Exception> result = await _dataSource
        .updateWeeklyTasksFirstDate(idFirstDateMap: idFirstDateMap);
    switch (result) {
      case Success():
        break;
      case Failure(
          exception: final Exception exc,
          methodName: final String? methodName,
        ):
        final Exception queryExc = queryError(methodName: methodName);
        return Failure(Exception("$exc\n$queryExc"));
    }
    return result;
  }

  /// ラベル情報変更保存メソッド
  ///
  ///  - [shouldReflect]: キャッシュに反映させるかどうか
  @override
  Future<Result<void, Exception>> saveLabelChanges({
    required List<ELabel> changedLabels,
    required bool shouldReflect,
  })
  // 折りたたみ用
  async {
    // 保存用 DTO に変換する
    final List<QLabel> qLabels =
        changedLabels.map<QLabel>(EToQLabel.toQLabel).toList();
    // データソースに保存する
    final Result<void, Exception> result = await _dataSource.saveLabels(
      qLabels: qLabels,
    );
    switch (result) {
      // region
      case Success():
        // キャッシュへの反映を指定した場合
        if (shouldReflect) {
          final List<CLabel> cLabels =
              changedLabels.map<CLabel>(EToCLabel.toCLabel).toList();
          // キャッシュがなかった場合、update は行われないが、
          // 必要になるのはフェッチのタイミングなので必ず行う必要はない
          // （キャッシュがある場合は、整合性のために update が必要）
          await _labelsCacheHandler.tryUpdateLabels(cLabels);
        }
        return Success(null);
      case Failure(
          exception: final Exception exc,
          methodName: final String? methodName,
        ):
        final Exception queryExc = queryError(methodName: methodName);
        return Failure(Exception("$exc\n$queryExc"));
      // endregion
    }
  }

  /// 新しいラベルの枠を作成し、その ID を返す
  @override
  Future<Result<void, Exception>> createNewLabel({
    required String title,
    required ETask firstETask,
  })
  // 折りたたみ用
  async {
    // 最初に登録するタスクの情報を、エンティティから クエリ用 DTO に移す
    final QTask firstQTask = EToQTask.toQTask(firstETask);
    // データソースに新しいラベルの枠を作って、その ID を取得する
    final Result<int, Exception> result = await _dataSource.createNewLabel(
      title: title,
      firstTask: firstQTask,
    );

    switch (result) {
      // region
      case Success(value: final int newId):
        // このメソッドの引数と、データソースから返された新しい ID から CLabel を用意する
        final CLabel createdCLabel = switch (firstETask) {
          // region
          EDailyTask(id: final int firstTaskId) => CLabel(
              title: title,
              labelId: newId,
              dailyIdList: TaskIdList([firstTaskId]),
              weeklyIdList: TaskIdList([]),
              monthlyIdList: TaskIdList([]),
              yearlyIdList: TaskIdList([]),
            ),
          EWeeklyTask(id: final int firstTaskId) => CLabel(
              title: title,
              labelId: newId,
              dailyIdList: TaskIdList([]),
              weeklyIdList: TaskIdList([firstTaskId]),
              monthlyIdList: TaskIdList([]),
              yearlyIdList: TaskIdList([]),
            ),
          EMonthlyTask(id: final int firstTaskId) => CLabel(
              title: title,
              labelId: newId,
              dailyIdList: TaskIdList([]),
              weeklyIdList: TaskIdList([]),
              monthlyIdList: TaskIdList([firstTaskId]),
              yearlyIdList: TaskIdList([]),
            ),
          EYearlyTask(id: final int firstTaskId) => CLabel(
              title: title,
              labelId: newId,
              dailyIdList: TaskIdList([]),
              weeklyIdList: TaskIdList([]),
              monthlyIdList: TaskIdList([]),
              yearlyIdList: TaskIdList([firstTaskId]),
            ),
          // endregion
        };
        // キャッシュがなかった場合、update は行われないが、
        // 必要になるのはフェッチのタイミングなので必ず行う必要はない
        // （キャッシュがある場合は、整合性のために update が必要）
        await _labelsCacheHandler.tryUpdateLabels([createdCLabel]);

        return Success(null);
      case Failure(
          exception: final Exception exc,
          methodName: final String? methodName,
        ):
        final Exception queryExc = queryError(methodName: methodName);
        return Failure(Exception("$exc\n$queryExc"));
      // endregion
    }
  }

  /// 新しい値を当てはめずに、現在のキャッシュを流す
  @override
  Future<Result<void, Exception>> outputCurrentTaskCache(TaskRec rec) async {
    try {
      // 指定のタスク種別に対応するキャッシュハンドラに、現在のキャッシュを流してもらう
      switch (rec) {
        // region
        case TaskRec.day:
          await _dailyTasksCacheHandler.outputCurrentCache();

        case TaskRec.week:
          await _weeklyTasksCacheHandler.outputCurrentCache();

        case TaskRec.month:
          await _monthlyTasksCacheHandler.outputCurrentCache();

        case TaskRec.year:
          await _yearlyTasksCacheHandler.outputCurrentCache();
        // endregion
      }
      return Success(null);
    } catch (e, st) {
      return Failure(
        Exception("$e\n$st"),
        methodName: "DataRepository.outputCurrentCache",
      );
    }
  }

  /// 各種設定を初期化する
  @override
  Future<Result<ESettingsMap, Exception>> initSettings({
    required int length,
  })
  // 折りたたみ用
  async {
    final Result<QSettingsMap, Exception> result =
        await _dataSource.initSettings(length: length);
    switch (result) {
      // region
      case Success(value: final QSettingsMap resultMap):
        // 返すデータの枠を用意する
        final Map<int, EPageSetting> returningMap = {};
        // 受け取ったデータを探索し、 returningMap に当てはめていく
        for (final qEntry in resultMap.entries) {
          final int pageId = qEntry.key;
          final QPageSetting qPageSetting = qEntry.value;
          returningMap[pageId] = EPageSetting(
            pageIndex: pageId,
            primaryAutoSaves: qPageSetting.primaryAutoSaves,
            reviewAutoSaves: qPageSetting.reviewAutoSaves,
          );
        }
        // 返す形に変換する
        final ESettingsMap eSettingsMap = ESettingsMap.fromMapCopy(
          returningMap,
        );
        return Success(eSettingsMap);
      case Failure(
          exception: final Exception exc,
          methodName: final String? methodName,
        ):
        throw queryError(details: "$exc", methodName: methodName);
      // endregion
    }
  }

  /// 設定値の変更を保存する
  @override
  Future<Result<void, Exception>> saveSettingChanges({
    required EPageSetting ePageSetting,
  })
  // 折りたたみ用
  async {
    // クエリ用 DTO を用意する
    final QPageSetting qPageSetting = QPageSetting(
      pageId: ePageSetting.pageIndex,
      primaryAutoSaves: ePageSetting.primaryAutoSaves,
      reviewAutoSaves: ePageSetting.reviewAutoSaves,
    );
    // データソースに保存する
    final Result<void, Exception> result = await _dataSource.saveSettingChanges(
      qPageSetting: qPageSetting,
    );
    switch (result) {
      // region
      case Success():
        return Success(null);
      case Failure(
          exception: final Exception exc,
          methodName: final String? methodName,
        ):
        final Exception queryExc = queryError(methodName: methodName);
        return Failure(Exception("$exc\n$queryExc"));
      // endregion
    }
  }

  /// タスクのアクセスを通知する
  @override
  void notifyDailyTaskAccess({required Date date}) {
    _dailyTasksCacheHandler.notifyAccess(key: date);
  }

  /// 週単位タスクのアクセスを通知する
  @override
  void notifyWeeklyTaskAccess({required UniqueWeek week}) {
    _weeklyTasksCacheHandler.notifyAccess(key: week);
  }

  /// 月単位タスクのアクセスを通知する
  @override
  void notifyMonthlyTaskAccess({required Month month}) {
    _monthlyTasksCacheHandler.notifyAccess(key: month);
  }

  /// 年単位タスクのアクセスを通知する
  @override
  void notifyYearlyTaskAccess({required int year}) {
    _yearlyTasksCacheHandler.notifyAccess(key: year);
  }
}
