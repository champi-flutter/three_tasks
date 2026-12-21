import 'package:three_tasks/use_case/output_data/tasks_output_data/tasks_output_data.dart';

/// 週単位タスクの監視を反映させるポート
abstract class WeeklyTasksPresenter {
  /// 更新を反映させる
  Future<void> present(
    WeeklyTaskOutputData newDataMap,
  );
}
