
import 'package:three_tasks/domain/entity/e_task/e_task.dart';
import 'package:three_tasks/use_case/input_data/task_input_data/task_input_data.dart';


extension UpdateETaskByInputData on ETask{
  void updateByInputData(TaskInputData inputData)=> update(
    newTitle: inputData.newTitle,
    newChecked: inputData.newChecked,
    newLabelId: inputData.newLabelId,
  );
}

// extension InputTaskListIntoEntity on TaskInputData{
//   /// エンティティに変換する
//   ETaskList inputIntoEntity(){
//     final ETaskListTempMap eTaskListTemp = ETaskListTempMap();
//     // InputData をエンティティに変換する
//     for (final currentITaskEntry in current.data) {
//       final int targetIndex = currentITaskEntry.index;
//       // エンティティのタスクに変換する
//       ETask eTask = IToETask.toETask(currentITaskEntry.value);
//       // 変更対象のタスクの値を更新する
//       if (targetIndex == position) {
//         eTask.updateByInputData(this);
//       }
//       eTaskListTemp[targetIndex] = eTask;
//     }
//     return ETaskList.fromTempMap(eTaskListTemp);
//   }
// }
