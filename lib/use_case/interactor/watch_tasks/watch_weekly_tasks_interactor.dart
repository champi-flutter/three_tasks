import 'package:custom_core_types/custom_core_types.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/domain/entity/e_task/e_task.dart';
import 'package:three_tasks/domain/entity/e_task/e_task_list.dart';
import 'package:three_tasks/use_case/input_boundary/watch_tasks/watch_weekly_tasks_use_case.dart';
import 'package:three_tasks/use_case/output_boundary/weekly_tasks_presenter.dart';
import 'package:three_tasks/use_case/output_data/o_task/converter/e_to_o_task.dart';
import 'package:three_tasks/use_case/output_data/o_task/o_task.dart';
import 'package:three_tasks/use_case/output_data/tasks_output_data/weekly_task_output_data.dart';
import 'package:three_tasks/use_case/repository_interface/data_repository.dart';
import 'package:three_tasks/use_case/stream_data/s_task/s_task.dart';
import 'package:three_tasks/use_case/stream_handler_interface/weekly_tasks_stream_handler.dart';

/// 日単位タスクの監視フローを実装するクラス
class WatchWeeklyTasksInteractor
    with NotificationFromUseCase
    implements WatchWeeklyTasksUseCase {
  // todo コンストラクタ
  WatchWeeklyTasksInteractor({
    required WeeklyTasksPresenter weeklyTasksPresenter,
    required WeeklyTasksStreamHandler weeklyTasksStreamHandler,
    required DataRepository dataRepository,
    required NotificationService notificationService,
    required LoadingService loadingService,
  })  : _presenter = weeklyTasksPresenter,
        _streamHandler = weeklyTasksStreamHandler,
        _repository = dataRepository,
        notificationService = notificationService,
        _loadingService = loadingService;

  // todo 依存先
  /// 受信データを反映させるポートのインスタンス
  final WeeklyTasksPresenter _presenter;

  /// ストリームを取り扱うクラスのインスタンス
  final WeeklyTasksStreamHandler _streamHandler;

  /// [DataRepository] のインスタンス
  final DataRepository _repository;

  /// 通知送信先（[NotificationService]）のインスタンス
  @override
  final NotificationService notificationService;

  /// ローディング機能呼び出し口
  final LoadingService _loadingService;

  /// このクラスがすでに起動済みかどうか
  bool _isInitialized = false;

  /// 監視を開始
  ///
  /// 【データ受信時の処理フロー】
  ///   1. データの型を変換する
  ///   2. 変換後のデータを反映させる
  ///
  @override
  Future<void> initAt(Date targetDate) => _loadingService.loadAsync(() async {
        try {
          // 初めての起動の場合
          if (!_isInitialized) {
            // 購読を開始する
            _initSubscription();
          }
          // 対象の日付のタスクデータの監視を開始する。
          _initWatching(targetDate: targetDate);
          _isInitialized = true;
        } catch (e, st) {
          // エラーを通知
          notifyError(content: "$e\n$st", specifiesLayer: true);
          _isInitialized = false;
        }
      });

  /// 購読を開始
  void _initSubscription() {
    try {
      _streamHandler.listen(
        onData: _onData,
      );
    } catch (e, st) {
      throw Exception(
        "購読エラー: WatchWeeklyTasksUseCase._initSubscription\n$e\n$st",
      );
    }
  }

  /// 対象日付（[targetDate]）のタスクの監視を開始するプライベートメソッド
  /// - キャッシュされているか確認する
  /// - [targetDate] の週次タスクのフェッチする
  /// - フェッチしたデータをキャッシュする
  Future<void> _initWatching({required Date targetDate}) async {
    try {
      final Result<bool, Exception> outputResult =
      await _repository.outputCurrentWeeklyCache(
        targetDate: targetDate,
      );
      switch (outputResult) {
        case Success(value: final didOutput):
          if (didOutput) {
            // キャッシュにあった場合はこちらの処理は終了
          }
          // キャッシュになかった場合
          else {
            // 当日の日単位タスクのフェッチする
            final Result<ETaskListSnapshot<EWeeklyTask>, Exception> fetched =
            await _repository.fetchWeeklyTasks(targetDate: targetDate);
            switch (fetched) {
            // region
              case Success(value: final eTaskListSnapshot):
                final eTaskList = eTaskListSnapshot.data;
                // フェッチしたデータをキャッシュする
                final Result<void, Exception> cachingResult =
                await _repository.cacheTaskChanges(eTaskList.pass());
                switch(cachingResult){
                // region
                  case Success():
                    break;
                  case Failure(
                  exception: final Exception exc,
                  methodName: final String? methodName,
                  ):
                    final Exception fetchExc = fetchError(methodName: methodName);
                    throw Exception("$exc\n$fetchExc");
                // endregion
                }
              case Failure(
              exception: final Exception exc,
              methodName: final String? methodName,
              ):
                final Exception fetchExc = fetchError(methodName: methodName);
                throw Exception("$exc\n$fetchExc");
            // endregion
            }
          }
        case Failure(
        exception: final Exception exc,
        methodName: final String? methodName,
        ):
          final Exception fetchExc = fetchError(methodName: methodName);
          throw Exception("$exc\n$fetchExc");
      }
    } catch (e, st) {
      rethrow;
    }
  }

  /// データ受信時の処理フロー
  ///
  ///   1. データの型を変換する
  ///   2. 変換後のデータを反映させる
  ///
  Future<void> _onData(
    Map<UniqueWeek, WeeklyTaskList<SWeeklyTask>> newDataMap,
  ) =>
      _loadingService.loadAsync(() async {
        try {
          // 変換後のデータを反映させる
          await _publishWeeklyTasks(newDataMap);
        } catch (e) {
          // プライベートだが、誰もキャッチできないので...
          notifyError(content: "データ受信時の処理のエラー: $e", specifiesLayer: true);
        }
      });

  /// データを反映させるプライベートメソッド
  Future<void> _publishWeeklyTasks(
    Map<UniqueWeek, WeeklyTaskList<SWeeklyTask>> newDataMap,
  )
  // 折りたたみ用
  async {
    try {
      final Map<UniqueWeek, WeeklyTaskList<OWeeklyTask>> outputTaskList =
          newDataMap.map(
        (key, sTaskList) => MapEntry(key, _convertToOTaskList(sTaskList)),
      );
      await _presenter.present(WeeklyTaskOutputData(outputTaskList));
    } catch (e, st) {
      throw Exception("データ反映時...\n$e\n$st");
    }
  }

  WeeklyTaskList<OWeeklyTask> _convertToOTaskList(
    WeeklyTaskList<SWeeklyTask> sTaskList,
  ) {
    return sTaskList.mapValues<OWeeklyTask>((sWeeklyTask) {
      // エンティティに変換する
      final EWeeklyTask eWeeklyTask = EWeeklyTask(
        id: sWeeklyTask.id,
        title: sWeeklyTask.title,
        isChecked: sWeeklyTask.isChecked,
        labelId: sWeeklyTask.labelId,
        review: sWeeklyTask.review,
        week: sWeeklyTask.week,
      );
      // OutputData に変換する
      return TaskOutputConverter.toOWeeklyTask(eWeeklyTask);
    }).toListAs<WeeklyTaskList<OWeeklyTask>>(
        WeeklyTaskList<OWeeklyTask>.fromIterable,
    );
  }

  /// todo このクラスの dispose
  @override
  void dispose() {
    _streamHandler.dispose();
  }
}
