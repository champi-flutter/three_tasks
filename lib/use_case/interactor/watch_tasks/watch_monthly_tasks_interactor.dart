import 'package:custom_core_types/custom_core_types.dart';
import 'package:riverpod_wrapper/riverpod_wrapper.dart';
import 'package:three_tasks/data_foundation/task_base/task_list.dart';
import 'package:three_tasks/domain/entity/e_task/e_task.dart';
import 'package:three_tasks/domain/entity/e_task/e_task_list.dart';
import 'package:three_tasks/use_case/input_boundary/watch_tasks/watch_monthly_tasks_use_case.dart';
import 'package:three_tasks/use_case/output_boundary/monthly_tasks_presenter.dart';
import 'package:three_tasks/use_case/output_data/o_task/converter/e_to_o_task.dart';
import 'package:three_tasks/use_case/output_data/o_task/o_task.dart';
import 'package:three_tasks/use_case/output_data/o_task/output_task_list.dart';
import 'package:three_tasks/use_case/output_data/tasks_output_data/tasks_output_data.dart';
import 'package:three_tasks/use_case/repository_interface/data_repository.dart';
import 'package:three_tasks/use_case/stream_data/s_task/stream_task_list.dart';
import 'package:three_tasks/use_case/stream_handler_interface/monthly_tasks_stream_handler.dart';

/// 月単位タスクの監視フローを実装するクラス
class WatchMonthlyTasksInteractor
    with NotificationFromUseCase
    implements WatchMonthlyTasksUseCase {
  // todo コンストラクタ
  WatchMonthlyTasksInteractor({
    required MonthlyTasksPresenter monthlyTasksPresenter,
    required MonthlyTasksStreamHandler monthlyTasksStreamHandler,
    required DataRepository dataRepository,
    required NotificationService notificationService,
    required LoadingService loadingService,
  })  : _monthlyTasksPresenter = monthlyTasksPresenter,
        _streamHandler = monthlyTasksStreamHandler,
        _repository = dataRepository,
        notificationService = notificationService,
        _loadingService = loadingService;

  // todo 依存先
  /// 受信データを反映させるポートのインスタンス
  final MonthlyTasksPresenter _monthlyTasksPresenter;

  /// ストリームを取り扱うクラスのインスタンス
  final MonthlyTasksStreamHandler _streamHandler;

  /// [DataRepository] のインスタンス
  final DataRepository _repository;

  /// ローディング機能呼び出し口
  final LoadingService _loadingService;

  /// 通知機能呼び出し口
  @override
  final NotificationService notificationService;

  /// このクラスがすでに起動済みかどうか
  bool _isInitialized = false;

  /// 対象日付（[targetMonth]）のデータの監視フローを開始する
  ///
  /// - [initAt] 初起動時に、ストリームハンドラに購読の開始を依頼し、
  /// リスナー（[_onData]）を登録する
  ///
  /// - [_onData]: データ受信時の処理フロー
  ///     - データの型を変換する
  ///     - 変換後のデータを反映させる
  ///
  /// - [targetMonth]の監視を開始する
  ///     - [targetMonth] の日単位タスクのフェッチする
  ///     - フェッチされたデータはキャッシュハンドラによってストリームに流され、 [_onData]
  /// が起動する
  ///
  @override
  Future<void> initAt(Month targetMonth) =>
      // 最初のデータの受信が完了するまでローディングを起動する
      _loadingService.loadAsync(() async {
        try {
          // 初めての起動の場合
          if (!_isInitialized) {
            // 購読を開始する
            _initSubscription();
          }
          // 対象の日付のタスクデータの監視を開始する。
          await _initWatching(targetMonth: targetMonth);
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

  /// 対象月（[targetMonth]）のタスクの監視を開始するプライベートメソッド
  /// - キャッシュされているか確認する
  /// - [targetMonth] の月次タスクのフェッチする
  /// - フェッチしたデータをキャッシュする
  Future<void> _initWatching({required Month targetMonth}) async {
    try {
      final Result<bool, Exception> outputResult =
          await _repository.outputCurrentMonthlyCache(
        targetMonth: targetMonth,
      );
      switch (outputResult) {
        case Success(value: final didOutput):
          if (didOutput) {
            // キャッシュにあった場合はこちらの処理は終了
          }
          // キャッシュになかった場合
          else {
            // 対象月の月次タスクのフェッチする
            final Result<ETaskListSnapshot<EMonthlyTask>, Exception> fetched =
                await _repository.fetchMonthlyTasks(targetMonth: targetMonth);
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
  Future<void> _onData(Map<Month, StreamTaskList<EMonthlyTask>> newDataMap) =>
      _loadingService.loadAsync(() async {
        try {
          // 各データ
          final Map<Month, OutputTaskList<OMonthlyTask>> outputTaskListMap =
              newDataMap.map(
            (month, streamTaskList) {
              // ストリームデータ → OutputData の変換をプライベートメソッドで実行する
              final OutputTaskList<OMonthlyTask> outputTaskList =
                  _convertStreamDataToOTaskList(streamTaskList.pass());
              return MapEntry(
                month,
                outputTaskList,
              );
            },
          );
          // 変換後のデータを反映させる
          await _publishMonthlyTasks(outputTaskListMap);
        } catch (e) {
          notifyError(content: "$e", specifiesLayer: true);
        }
      });

  /// ストリームのタスクリストを、OutputData の [TaskList] に変換する
  /// プライベートメソッド
  OutputTaskList<OMonthlyTask> _convertStreamDataToOTaskList(
    StreamTaskListSnapshot<EMonthlyTask> streamTaskList,
  )
  // 折りたたみ用
  {
    // ストリームデータ → エンティティの変換をプライベートメソッドで実行する
    final ETaskList<EMonthlyTask> eTaskList = _convertStreamDataToEntity(
      streamTaskList,
    );
    return eTaskList.toOutputTaskList();
  }

  /// ETaskList のロジックを使ってタスクの配置を調整する
  ETaskList<EMonthlyTask> _convertStreamDataToEntity(
    StreamTaskListSnapshot<EMonthlyTask> streamTaskList,
  )
  // 折りたたみ用
  {
    final List<EMonthlyTask> taskListTemp = streamTaskList.data.toValueList(
      growable: false,
    );
    // エンティティに変換する（配置などのドメインルールはここで適用される）
    return taskListTemp.toETaskList();
  }

  /// データを反映させるプライベートメソッド
  Future<void> _publishMonthlyTasks(
    Map<Month, OutputTaskList<OMonthlyTask>> newDataMap,
  ) async =>
      await _monthlyTasksPresenter.present(
        MonthlyTaskOutputData(newDataMap),
      );

  /// todo このクラスの dispose
  @override
  void dispose() {
    _streamHandler.dispose();
  }
}
