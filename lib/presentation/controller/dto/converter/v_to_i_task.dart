import 'package:three_tasks/presentation/view_state/v_task/v_task.dart';
import 'package:three_tasks/use_case/input_data/i_task/i_task.dart';

class VToITask {
  static ITask toITask(VTask vTask) => switch(vTask){
    VDailyTask()=>toIDailyTask(vTask),
    VWeeklyTask()=>toIWeeklyTask(vTask),
    VMonthlyTask()=>toIMonthlyTask(vTask),
    VYearlyTask()=>toIYearlyTask(vTask),
  };

  static IDailyTask toIDailyTask(VDailyTask task) =>
      IDailyTask(
        title: task.title,
        id: task.id,
        isChecked: task.isChecked,
        labelId: task.labelId,
        review: task.review,
        date: task.date,
      );

  static IWeeklyTask toIWeeklyTask(VWeeklyTask task) =>
      IWeeklyTask(
        title: task.title,
        id: task.id,
        isChecked: task.isChecked,
        labelId: task.labelId,
        review: task.review,
        week: task.week,
      );

  static IMonthlyTask toIMonthlyTask(VMonthlyTask task) =>
      IMonthlyTask(
        title: task.title,
        id: task.id,
        isChecked: task.isChecked,
        labelId: task.labelId,
        review: task.review,
        month: task.month,
      );

  static IYearlyTask toIYearlyTask(VYearlyTask task) =>
      IYearlyTask(
        title: task.title,
        id: task.id,
        isChecked: task.isChecked,
        labelId: task.labelId,
        review: task.review,
        year: task.year,
      );

  VToITask._();
}

bool _genTest(List<int> a, List<int> b) {
  bool isValid = false;
  int sumA = a.fold<int>(0, (acc, value) => acc + value);
  int sumB = b.fold<int>(0, (acc, value) => acc + value);
  final sum = sumA * sumB;
  isValid = sum % 2 == 0;
  return isValid;
}