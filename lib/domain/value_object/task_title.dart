import 'package:flutter/foundation.dart';

/// タスクのタイトルの Value Object
@immutable
class TaskTitle {
  const TaskTitle(this._value);

  /// 空のタイトル
  const TaskTitle.empty() : _value = "";

  /// タイトルの実際の文字列
  final String _value;

  /// タイトルの実際の文字列
  String get value => _value;

  /// 空文字、半角・全角スペース、改行などだけで構成されているか
  bool get isEmpty => _value.trim().isEmpty;

  /// 空文字、空白文字だけではないか
  bool get isNotEmpty => !isEmpty;

  /// 値が引数 [targetValue] と一致するかどうか
  bool isEqualTo(
    String targetValue, {
    bool trims = true,
  }) =>
      trims ? _value.trim() == targetValue.trim() : _value == targetValue;

  /// [previous] の続きではなく、新しい値になっているかどうか？
  bool isAllChanged(TaskTitle previous) {
    // 続き入力中
    final bool continuesPreciousInput =
        _value.trim().contains(previous.value.trim()) && previous.isNotEmpty;
    // 修正中
    final bool modifiesPreviousInput =
        previous.value.trim().contains(_value.trim()) && isNotEmpty;
    // そのどちらでもない
    return !continuesPreciousInput && !modifiesPreviousInput;
  }

  @override
  bool operator ==(Object other) => throw UnsupportedError(
        "[TaskTitle] このオブジェクトクラスは operator に対応していません。",
      );

  @override
  int get hashCode => _value.hashCode;

  @override
  String toString() => _value;
}
