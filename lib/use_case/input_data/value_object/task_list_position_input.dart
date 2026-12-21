

import 'package:custom_core_types/custom_core_types.dart';

/// タスクリストの「座」の入力情報
class TaskListPositionInput extends RangedInt {
  TaskListPositionInput(super.value) : super(min: -1, max: 2); // 入力ルール

  /// 「座」を指定する情報かどうか
  bool get isAssigned => value != -1;

  // int get inputValue => value;
}

// /// 「座」を指定する情報かどうか
// bool get _isAssigned => value != -1;
//
// TaskListPosition? toPositionValue () =>
//     _isAssigned ? TaskListPosition(value) : null;
//
// @override
// @protected
// int get value => super.value;
