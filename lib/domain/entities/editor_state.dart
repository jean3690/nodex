import 'package:equatable/equatable.dart';
import 'file_type.dart';

/// 编辑器视图模式
enum EditorViewMode {
  edit,    // 纯编辑
  preview, // 纯预览
  split,   // 双栏
}

/// 编辑器状态实体
class EditorState extends Equatable {
  final String? filePath;
  final String fileName;
  final String content;
  final FileType fileType;
  final EditorViewMode viewMode;
  final String encoding;
  final bool isModified;
  final bool isReadOnly;
  final int cursorPosition;
  final int selectionStart;
  final int selectionEnd;
  final bool showLineNumbers;
  final bool wordWrap;
  final bool isLocked;

  const EditorState({
    this.filePath,
    this.fileName = '未命名',
    this.content = '',
    this.fileType = FileType.plainText,
    this.viewMode = EditorViewMode.edit,
    this.encoding = 'UTF-8',
    this.isModified = false,
    this.isReadOnly = false,
    this.cursorPosition = 0,
    this.selectionStart = 0,
    this.selectionEnd = 0,
    this.showLineNumbers = true,
    this.wordWrap = true,
    this.isLocked = false,
  });

  /// 是否有选中文本
  bool get hasSelection => selectionStart != selectionEnd;

  /// 选中的文本
  String get selectedText {
    if (!hasSelection) return '';
    final start = selectionStart < selectionEnd ? selectionStart : selectionEnd;
    final end = selectionStart < selectionEnd ? selectionEnd : selectionStart;
    return content.substring(start, end);
  }

  /// 复制并修改
  EditorState copyWith({
    String? filePath,
    String? fileName,
    String? content,
    FileType? fileType,
    EditorViewMode? viewMode,
    String? encoding,
    bool? isModified,
    bool? isReadOnly,
    int? cursorPosition,
    int? selectionStart,
    int? selectionEnd,
    bool? showLineNumbers,
    bool? wordWrap,
    bool? isLocked,
  }) {
    return EditorState(
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      content: content ?? this.content,
      fileType: fileType ?? this.fileType,
      viewMode: viewMode ?? this.viewMode,
      encoding: encoding ?? this.encoding,
      isModified: isModified ?? this.isModified,
      isReadOnly: isReadOnly ?? this.isReadOnly,
      cursorPosition: cursorPosition ?? this.cursorPosition,
      selectionStart: selectionStart ?? this.selectionStart,
      selectionEnd: selectionEnd ?? this.selectionEnd,
      showLineNumbers: showLineNumbers ?? this.showLineNumbers,
      wordWrap: wordWrap ?? this.wordWrap,
      isLocked: isLocked ?? this.isLocked,
    );
  }

  @override
  List<Object?> get props => [
        filePath,
        fileName,
        content,
        fileType,
        viewMode,
        encoding,
        isModified,
        isReadOnly,
        cursorPosition,
        selectionStart,
        selectionEnd,
        showLineNumbers,
        wordWrap,
        isLocked,
      ];
}
