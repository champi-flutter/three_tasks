

import 'package:custom_core_types/custom_core_types.dart';

/// タスクリストの「座」の情報
class TaskListPosition extends RangedInt {
  TaskListPosition(super.value) : super(min: 0, max: 2); // ドメインルール
}