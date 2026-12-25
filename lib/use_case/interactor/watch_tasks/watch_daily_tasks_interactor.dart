import 'package:custom_core_types/custom_core_types.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/domain/entity/e_task/e_task.dart';
import 'package:three_tasks/domain/entity/e_task/e_task_list.dart';
import 'package:three_tasks/use_case/input_boundary/watch_tasks/watch_daily_tasks_use_case.dart';
import 'package:three_tasks/use_case/output_boundary/daily_tasks_presenter.dart';
import 'package:three_tasks/use_case/output_data/o_task/o_task.dart';
import 'package:three_tasks/use_case/output_data/o_task/output_task_list.dart';
import 'package:three_tasks/use_case/output_data/tasks_output_data/tasks_output_data.dart';
import 'package:three_tasks/use_case/repository_interface/data_repository.dart';
import 'package:three_tasks/use_case/stream_data/s_task/stream_task_list.dart';
import 'package:three_tasks/use_case/stream_handler_interface/daily_tasks_stream_handler.dart';

/// 日単位タスクの監視フローを実装するクラス
class WatchDailyTasksInteractor
    with NotificationFromUseCase
    implements WatchDailyTasksUseCase {
  // todo コンストラクタ
  WatchDailyTasksInteractor({
    required DailyTasksPresenter dailyTasksPresenter,
    required DailyTasksStreamHandler dailyTasksStreamHandler,
    required DataRepository dataRepository,
    required NotificationService notificationService,
    required LoadingService loadingService,
  })  : _dailyTasksPresenter = dailyTasksPresenter,
        _streamHandler = dailyTasksStreamHandler,
        _repository = dataRepository,
        notificationService = notificationService,
        _loadingService = loadingService;

  // todo 依存先
  /// 受信データを反映させるポートのインスタンス
  final DailyTasksPresenter _dailyTasksPresenter;

  /// ストリームを取り扱うクラスのインスタンス
  final DailyTasksStreamHandler _streamHandler;

  /// [DataRepository] のインスタンス
  final DataRepository _repository;

  /// ローディング機能呼び出し口
  final LoadingService _loadingService;

  /// 通知機能呼び出し口
  @override
  final NotificationService notificationService;

  /// このクラスがすでに起動済みかどうか
  bool _isInitialized = false;

  /// 対象日付（[targetDate]）のデータの監視フローを開始する
  ///
  /// - [initAt] 初起動時に、ストリームハンドラに購読の開始を依頼し、
  /// リスナー（[_onData]）を登録する
  ///
  /// - [_onData]: データ受信時の処理フロー
  ///     - データの型を変換する
  ///     - 変換後のデータを反映させる
  ///
  /// - [targetDate]の監視を開始する
  ///     - [targetDate] の日単位タスクのフェッチする
  ///     - フェッチされたデータはキャッシュハンドラによってストリームに流され、 [_onData]
  /// が起動する
  ///
  @override
  Future<void> initAt(Date targetDate) =>
      // 最初のデータの受信が完了するまでローディングを起動する
      _loadingService.loadAsync(() async {
        try {
          // 初めての起動の場合
          if (!_isInitialized) {
            // 購読を開始する
            _initSubscription();
          }
          // 対象の日付のタスクデータの監視を開始する。
          await _initWatching(targetDate: targetDate);
          _isInitialized = true;
        } catch (e, st) {
          _isInitialized = false;
          // エラーを通知
          notifyError(content: "$e\n$st");
        }
      });

  /// 購読を開始
  void _initSubscription() {
    try {
      _streamHandler.listen(
        onData: _onData,
      );
    } catch (_) {
      rethrow;
    }
  }

  /// 対象日付（[targetDate]）のタスクの監視を開始するプライベートメソッド
  /// - キャッシュされているか確認する
  /// - [targetDate] の日次タスクのフェッチする
  /// - フェッチしたデータをキャッシュする
  Future<void> _initWatching({required Date targetDate}) async {
    try {
      final Result<bool, Exception> outputResult =
      await _repository.outputCurrentDailyCache(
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
            final Result<ETaskListSnapshot<EDailyTask>, Exception> fetched =
            await _repository.fetchDailyTasks(targetDate: targetDate);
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
  Future<void> _onData(Map<Date, StreamTaskList<EDailyTask>> newDataMap) =>
      _loadingService.loadAsync(() async {
        try {
          // 各データ
          final Map<Date, OutputTaskList<ODailyTask>> outputTaskListMap =
              newDataMap.map(
            (date, streamTaskList) {
              // ストリームデータ → OutputData の変換をプライベートメソッドで実行する
              final OutputTaskList<ODailyTask> outputTaskList =
                  _convertStreamDataToOTaskList(streamTaskList.pass());
              return MapEntry(
                date,
                outputTaskList,
              );
            },
          );
          // 変換後のデータを反映させる
          await _publishDailyTasks(outputTaskListMap);
        } catch (e, st) {
          notifyError(content: "$e\n$st", specifiesLayer: true);
        }
      });

  /// ストリームのタスクリストを、OutputData の [TaskList] に変換する
  /// プライベートメソッド
  OutputTaskList<ODailyTask> _convertStreamDataToOTaskList(
    StreamTaskListSnapshot<EDailyTask> streamTaskList,
  )
  // 折りたたみ用
  {
    // ストリームデータ → エンティティの変換をプライベートメソッドで実行する
    final ETaskList<EDailyTask> eTaskList = _convertStreamDataToEntity(
      streamTaskList,
    );
    return eTaskList.toOutputTaskList();
  }

  /// ETaskList のロジックを使ってタスクの配置を調整する
  ETaskList<EDailyTask> _convertStreamDataToEntity(
    StreamTaskListSnapshot<EDailyTask> streamTaskList,
  )
  // 折りたたみ用
  {
    final List<EDailyTask> taskListTemp = streamTaskList.data.toValueList(
      growable: false,
    );
    // エンティティに変換する（配置などのドメインルールはここで適用される）
    return taskListTemp.toETaskList();
  }

  /// データを反映させるプライベートメソッド
  Future<void> _publishDailyTasks(
    Map<Date, OutputTaskList<ODailyTask>> newDataMap,
  ) async =>
      await _dailyTasksPresenter.present(
        DailyTaskOutputData(newDataMap),
      );

  /// todo このクラスの dispose
  @override
  void dispose() {
    _streamHandler.dispose();
  }
}
