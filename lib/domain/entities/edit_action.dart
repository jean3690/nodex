import 'package:equatable/equatable.dart';

/// 编辑操作类型
enum EditActionType {
  insert,
  delete,
  replace,
}

/// 编辑操作（用于撤销/重做）
class EditAction extends Equatable {
  final EditActionType type;
  final int start;
  final int end;
  final String oldText;
  final String newText;
  final DateTime timestamp;

  const EditAction({
    required this.type,
    required this.start,
    required this.end,
    required this.oldText,
    required this.newText,
    required this.timestamp,
  });

  /// 创建插入操作
  factory EditAction.insert(int position, String text) {
    return EditAction(
      type: EditActionType.insert,
      start: position,
      end: position + text.length,
      oldText: '',
      newText: text,
      timestamp: DateTime.now(),
    );
  }

  /// 创建删除操作
  factory EditAction.delete(int start, int end, String deletedText) {
    return EditAction(
      type: EditActionType.delete,
      start: start,
      end: end,
      oldText: deletedText,
      newText: '',
      timestamp: DateTime.now(),
    );
  }

  /// 创建替换操作
  factory EditAction.replace(
    int start,
    int end,
    String oldText,
    String newText,
  ) {
    return EditAction(
      type: EditActionType.replace,
      start: start,
      end: end,
      oldText: oldText,
      newText: newText,
      timestamp: DateTime.now(),
    );
  }

  /// 应用操作到文本
  String apply(String text) {
    switch (type) {
      case EditActionType.insert:
        return text.substring(0, start) + newText + text.substring(start);
      case EditActionType.delete:
        return text.substring(0, start) + text.substring(end);
      case EditActionType.replace:
        return text.substring(0, start) + newText + text.substring(end);
    }
  }

  /// 获取反向操作（用于撤销）
  EditAction get reverse {
    return EditAction(
      type: type == EditActionType.insert
          ? EditActionType.delete
          : type == EditActionType.delete
              ? EditActionType.insert
              : EditActionType.replace,
      start: start,
      end: start + newText.length,
      oldText: newText,
      newText: oldText,
      timestamp: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [type, start, end, oldText, newText, timestamp];
}
