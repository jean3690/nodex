import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/domain.dart';
import '../../../core/core.dart';

/// 编辑器状态
class EditorBlocState extends Equatable {
  final EditorState editorState;
  final List<EditAction> undoStack;
  final List<EditAction> redoStack;
  final bool isLoading;
  final String? error;
  final bool hasUnsavedChanges;

  const EditorBlocState({
    required this.editorState,
    this.undoStack = const [],
    this.redoStack = const [],
    this.isLoading = false,
    this.error,
    this.hasUnsavedChanges = false,
  });

  factory EditorBlocState.initial() => EditorBlocState(
        editorState: const EditorState(),
      );

  EditorBlocState copyWith({
    EditorState? editorState,
    List<EditAction>? undoStack,
    List<EditAction>? redoStack,
    bool? isLoading,
    String? error,
    bool? hasUnsavedChanges,
  }) {
    return EditorBlocState(
      editorState: editorState ?? this.editorState,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
    );
  }

  /// 是否可以撤销
  bool get canUndo => undoStack.isNotEmpty;

  /// 是否可以重做
  bool get canRedo => redoStack.isNotEmpty;

  /// 获取统计信息
  String get stats => TextUtils.formatStats(editorState.content);

  @override
  List<Object?> get props => [
        editorState,
        undoStack,
        redoStack,
        isLoading,
        error,
        hasUnsavedChanges,
      ];
}

/// 编辑器事件
abstract class EditorEvent extends Equatable {
  const EditorEvent();

  @override
  List<Object?> get props => [];
}

class LoadFile extends EditorEvent {
  final String filePath;

  const LoadFile(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

class NewFile extends EditorEvent {
  final FileType fileType;

  const NewFile(this.fileType);

  @override
  List<Object?> get props => [fileType];
}

class UpdateContent extends EditorEvent {
  final String content;
  final int cursorPosition;
  final int? selectionStart;
  final int? selectionEnd;

  const UpdateContent(
    this.content, {
    this.cursorPosition = 0,
    this.selectionStart,
    this.selectionEnd,
  });

  @override
  List<Object?> get props => [content, cursorPosition, selectionStart, selectionEnd];
}

class SaveFile extends EditorEvent {
  final String? newPath;
  final String? encoding;

  const SaveFile({this.newPath, this.encoding});

  @override
  List<Object?> get props => [newPath, encoding];
}

class Undo extends EditorEvent {}

class Redo extends EditorEvent {}

class SetViewMode extends EditorEvent {
  final EditorViewMode viewMode;

  const SetViewMode(this.viewMode);

  @override
  List<Object?> get props => [viewMode];
}

class SetEncoding extends EditorEvent {
  final String encoding;

  const SetEncoding(this.encoding);

  @override
  List<Object?> get props => [encoding];
}

class ToggleLineNumbers extends EditorEvent {}

class ToggleWordWrap extends EditorEvent {}

class ToggleLock extends EditorEvent {}

class InsertText extends EditorEvent {
  final String text;
  final int position;

  const InsertText(this.text, this.position);

  @override
  List<Object?> get props => [text, position];
}

class FindText extends EditorEvent {
  final String query;
  final bool caseSensitive;
  final bool wholeWord;

  const FindText({
    required this.query,
    this.caseSensitive = false,
    this.wholeWord = false,
  });

  @override
  List<Object?> get props => [query, caseSensitive, wholeWord];
}

class ReplaceText extends EditorEvent {
  final String query;
  final String replacement;
  final bool caseSensitive;
  final bool wholeWord;
  final bool replaceAll;

  const ReplaceText({
    required this.query,
    required this.replacement,
    this.caseSensitive = false,
    this.wholeWord = false,
    this.replaceAll = false,
  });

  @override
  List<Object?> get props => [query, replacement, caseSensitive, wholeWord, replaceAll];
}

class RestoreCache extends EditorEvent {}

class ClearCache extends EditorEvent {}

// ========== 基础编辑操作 ==========

class CutText extends EditorEvent {}

class CopyText extends EditorEvent {}

class PasteText extends EditorEvent {
  final String text;

  const PasteText(this.text);

  @override
  List<Object?> get props => [text];
}

class SelectAll extends EditorEvent {}

class SelectLine extends EditorEvent {
  final int lineNumber;

  const SelectLine(this.lineNumber);

  @override
  List<Object?> get props => [lineNumber];
}

class Indent extends EditorEvent {
  final bool unindent;

  const Indent({this.unindent = false});

  @override
  List<Object?> get props => [unindent];
}

class DeleteLine extends EditorEvent {
  final int? lineNumber;

  const DeleteLine([this.lineNumber]);

  @override
  List<Object?> get props => [lineNumber];
}

class DuplicateLine extends EditorEvent {}

class MoveLineUp extends EditorEvent {}

class MoveLineDown extends EditorEvent {}

class ToUpperCase extends EditorEvent {}

class ToLowerCase extends EditorEvent {}

/// 编辑器 BLoC
class EditorBloc extends Bloc<EditorEvent, EditorBlocState> {
  final FileRepository _fileRepository;
  final EditorRepository _editorRepository;
  final SettingsRepository _settingsRepository;
  Timer? _autoCacheTimer;
  Timer? _autoSaveTimer;

  EditorBloc({
    required FileRepository fileRepository,
    required EditorRepository editorRepository,
    required SettingsRepository settingsRepository,
  })  : _fileRepository = fileRepository,
        _editorRepository = editorRepository,
        _settingsRepository = settingsRepository,
        super(EditorBlocState.initial()) {
    on<LoadFile>(_onLoadFile);
    on<NewFile>(_onNewFile);
    on<UpdateContent>(_onUpdateContent);
    on<SaveFile>(_onSaveFile);
    on<Undo>(_onUndo);
    on<Redo>(_onRedo);
    on<SetViewMode>(_onSetViewMode);
    on<SetEncoding>(_onSetEncoding);
    on<ToggleLineNumbers>(_onToggleLineNumbers);
    on<ToggleWordWrap>(_onToggleWordWrap);
    on<ToggleLock>(_onToggleLock);
    on<InsertText>(_onInsertText);
    on<FindText>(_onFindText);
    on<ReplaceText>(_onReplaceText);
    on<RestoreCache>(_onRestoreCache);
    on<ClearCache>(_onClearCache);
    // 基础编辑操作
    on<CutText>(_onCutText);
    on<CopyText>(_onCopyText);
    on<PasteText>(_onPasteText);
    on<SelectAll>(_onSelectAll);
    on<SelectLine>(_onSelectLine);
    on<Indent>(_onIndent);
    on<DeleteLine>(_onDeleteLine);
    on<DuplicateLine>(_onDuplicateLine);
    on<MoveLineUp>(_onMoveLineUp);
    on<MoveLineDown>(_onMoveLineDown);
    on<ToUpperCase>(_onToUpperCase);
    on<ToLowerCase>(_onToLowerCase);
  }

  Future<void> _onLoadFile(
    LoadFile event,
    Emitter<EditorBlocState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    try {
      final fileInfo = await _fileRepository.getFileInfo(event.filePath);
      if (fileInfo == null) {
        emit(state.copyWith(isLoading: false, error: '文件不存在'));
        return;
      }

      final encoding = await _fileRepository.detectEncoding(event.filePath);
      final content = await _fileRepository.readFile(
        event.filePath,
        encoding: encoding,
      );

      // 加载撤销/重做栈
      final stacks = await _editorRepository.loadUndoRedoStack(event.filePath);
      final undoStack = stacks?.$1 ?? [];
      final redoStack = stacks?.$2 ?? [];

      emit(state.copyWith(
        editorState: state.editorState.copyWith(
          filePath: event.filePath,
          fileName: fileInfo.name,
          content: content,
          fileType: fileInfo.type,
          encoding: encoding,
          isModified: false,
        ),
        undoStack: undoStack,
        redoStack: redoStack,
        isLoading: false,
        hasUnsavedChanges: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  void _onNewFile(
    NewFile event,
    Emitter<EditorBlocState> emit,
  ) {
    emit(state.copyWith(
      editorState: EditorState(
        fileName: '未命名',
        content: '',
        fileType: event.fileType,
      ),
      undoStack: [],
      redoStack: [],
      hasUnsavedChanges: false,
    ));
  }

  void _onUpdateContent(
    UpdateContent event,
    Emitter<EditorBlocState> emit,
  ) {
    final oldContent = state.editorState.content;
    final newContent = event.content;

    // 创建编辑操作
    EditAction? action;
    if (oldContent != newContent) {
      // 简化处理：记录整个变更
      action = EditAction.replace(
        0,
        oldContent.length,
        oldContent,
        newContent,
      );
    }

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: event.content,
        cursorPosition: event.cursorPosition,
        selectionStart: event.selectionStart ?? state.editorState.selectionStart,
        selectionEnd: event.selectionEnd ?? state.editorState.selectionEnd,
        isModified: true,
      ),
      undoStack: action != null
          ? [...state.undoStack, action]
          : state.undoStack,
      hasUnsavedChanges: true,
    ));

    // 自动缓存
    _autoCache();
    // 设置自动保存
    _setupAutoSave();
  }

  Future<void> _onSaveFile(
    SaveFile event,
    Emitter<EditorBlocState> emit,
  ) async {
    try {
      final filePath = event.newPath ?? state.editorState.filePath;
      if (filePath == null) {
        emit(state.copyWith(error: '请先选择保存位置'));
        return;
      }

      await _fileRepository.saveFile(
        filePath,
        state.editorState.content,
        encoding: event.encoding ?? state.editorState.encoding,
      );

      // 保存撤销/重做栈
      await _editorRepository.saveUndoRedoStack(
        filePath,
        state.undoStack,
        state.redoStack,
      );

      // 清除缓存
      await _editorRepository.clearCache();

      emit(state.copyWith(
        editorState: state.editorState.copyWith(
          filePath: filePath,
          isModified: false,
          encoding: event.encoding ?? state.editorState.encoding,
        ),
        hasUnsavedChanges: false,
      ));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  void _onUndo(
    Undo event,
    Emitter<EditorBlocState> emit,
  ) {
    if (!state.canUndo) return;

    final lastAction = state.undoStack.last;
    final newContent = lastAction.reverse.apply(state.editorState.content);

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: newContent,
        isModified: true,
      ),
      undoStack: state.undoStack.sublist(0, state.undoStack.length - 1),
      redoStack: [...state.redoStack, lastAction],
      hasUnsavedChanges: true,
    ));
  }

  void _onRedo(
    Redo event,
    Emitter<EditorBlocState> emit,
  ) {
    if (!state.canRedo) return;

    final lastAction = state.redoStack.last;
    final newContent = lastAction.apply(state.editorState.content);

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: newContent,
        isModified: true,
      ),
      redoStack: state.redoStack.sublist(0, state.redoStack.length - 1),
      undoStack: [...state.undoStack, lastAction],
      hasUnsavedChanges: true,
    ));
  }

  void _onSetViewMode(
    SetViewMode event,
    Emitter<EditorBlocState> emit,
  ) {
    emit(state.copyWith(
      editorState: state.editorState.copyWith(viewMode: event.viewMode),
    ));
  }

  void _onSetEncoding(
    SetEncoding event,
    Emitter<EditorBlocState> emit,
  ) {
    emit(state.copyWith(
      editorState: state.editorState.copyWith(encoding: event.encoding),
    ));
  }

  void _onToggleLineNumbers(
    ToggleLineNumbers event,
    Emitter<EditorBlocState> emit,
  ) {
    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        showLineNumbers: !state.editorState.showLineNumbers,
      ),
    ));
  }

  void _onToggleWordWrap(
    ToggleWordWrap event,
    Emitter<EditorBlocState> emit,
  ) {
    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        wordWrap: !state.editorState.wordWrap,
      ),
    ));
  }

  void _onToggleLock(
    ToggleLock event,
    Emitter<EditorBlocState> emit,
  ) {
    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        isLocked: !state.editorState.isLocked,
      ),
    ));
  }

  void _onInsertText(
    InsertText event,
    Emitter<EditorBlocState> emit,
  ) {
    if (state.editorState.isLocked) return;

    final content = state.editorState.content;
    final newContent = content.substring(0, event.position) +
        event.text +
        content.substring(event.position);

    final action = EditAction.insert(event.position, event.text);

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: newContent,
        cursorPosition: event.position + event.text.length,
        isModified: true,
      ),
      undoStack: [...state.undoStack, action],
      redoStack: [],
      hasUnsavedChanges: true,
    ));
  }

  void _onFindText(
    FindText event,
    Emitter<EditorBlocState> emit,
  ) {
    // 查找逻辑会在 UI 层处理
  }

  void _onReplaceText(
    ReplaceText event,
    Emitter<EditorBlocState> emit,
  ) {
    if (event.query.isEmpty) return;

    final newContent = TextUtils.replaceAll(
      state.editorState.content,
      event.query,
      event.replacement,
      caseSensitive: event.caseSensitive,
      wholeWord: event.wholeWord,
    );

    if (newContent != state.editorState.content) {
      final action = EditAction.replace(
        0,
        state.editorState.content.length,
        state.editorState.content,
        newContent,
      );

      emit(state.copyWith(
        editorState: state.editorState.copyWith(
          content: newContent,
          isModified: true,
        ),
        undoStack: [...state.undoStack, action],
        redoStack: [],
        hasUnsavedChanges: true,
      ));
    }
  }

  Future<void> _onRestoreCache(
    RestoreCache event,
    Emitter<EditorBlocState> emit,
  ) async {
    final cached = await _editorRepository.loadCache();
    if (cached != null) {
      emit(state.copyWith(
        editorState: cached,
        hasUnsavedChanges: cached.isModified,
      ));
    }
  }

  Future<void> _onClearCache(
    ClearCache event,
    Emitter<EditorBlocState> emit,
  ) async {
    await _editorRepository.clearCache();
  }

  // ========== 基础编辑操作实现 ==========

  void _onCutText(CutText event, Emitter<EditorBlocState> emit) {
    if (state.editorState.isLocked) return;
    if (!state.editorState.hasSelection) return;

    final content = state.editorState.content;
    final start = state.editorState.selectionStart;
    final end = state.editorState.selectionEnd;
    final selectedText = content.substring(start, end);

    // 删除选中内容
    final newContent = content.substring(0, start) + content.substring(end);

    final action = EditAction.delete(start, end, selectedText);

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: newContent,
        selectionEnd: start,
        isModified: true,
      ),
      undoStack: [...state.undoStack, action],
      redoStack: [],
      hasUnsavedChanges: true,
    ));

    // 返回剪切的文本供 UI 层使用
    // Note: 实际剪贴板操作在 UI 层处理
  }

  void _onCopyText(CopyText event, Emitter<EditorBlocState> emit) {
    // Note: 实际剪贴板操作在 UI 层处理
    // 这里只提供信号，UI 层会读取 state.editorState.selectedText
  }

  void _onPasteText(PasteText event, Emitter<EditorBlocState> emit) {
    if (state.editorState.isLocked) return;

    final content = state.editorState.content;
    final start = state.editorState.selectionStart;
    final end = state.editorState.selectionEnd;

    String newContent;
    int newCursorPos;

    if (start != end) {
      // 有选区，替换选中内容
      newContent = content.substring(0, start) + event.text + content.substring(end);
      newCursorPos = start + event.text.length;
    } else {
      // 无选区，插入
      newContent = content.substring(0, start) + event.text + content.substring(start);
      newCursorPos = start + event.text.length;
    }

    final action = EditAction.insert(start, event.text);

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: newContent,
        cursorPosition: newCursorPos,
        selectionStart: newCursorPos,
        selectionEnd: newCursorPos,
        isModified: true,
      ),
      undoStack: [...state.undoStack, action],
      redoStack: [],
      hasUnsavedChanges: true,
    ));
  }

  void _onSelectAll(SelectAll event, Emitter<EditorBlocState> emit) {
    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        selectionStart: 0,
        selectionEnd: state.editorState.content.length,
      ),
    ));
  }

  void _onSelectLine(SelectLine event, Emitter<EditorBlocState> emit) {
    final content = state.editorState.content;
    final (start, end) = TextUtilsExtension.getLineRange(content, event.lineNumber);

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        selectionStart: start,
        selectionEnd: end,
        cursorPosition: end,
      ),
    ));
  }

  void _onIndent(Indent event, Emitter<EditorBlocState> emit) {
    if (state.editorState.isLocked) return;

    final content = state.editorState.content;
    final start = state.editorState.selectionStart;
    final end = state.editorState.selectionEnd;
    const indent = '  '; // 2 空格缩进

    String newContent;
    int newStart = start;
    int newEnd = end;

    if (event.unindent) {
      newContent = TextUtilsExtension.unindentSelection(content, start, end, indent);
      // 调整选区位置
      final lineStart = content.lastIndexOf('\n', start - 1) + 1;
      if (content.substring(lineStart).startsWith(indent)) {
        newStart = start - indent.length;
        newEnd = end - indent.length;
      }
    } else {
      newContent = TextUtilsExtension.indentSelection(content, start, end, indent);
      newStart = start + indent.length;
      newEnd = end + indent.length;
    }

    final action = EditAction.replace(0, content.length, content, newContent);

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: newContent,
        selectionStart: newStart.clamp(0, newContent.length),
        selectionEnd: newEnd.clamp(0, newContent.length),
        isModified: true,
      ),
      undoStack: [...state.undoStack, action],
      redoStack: [],
      hasUnsavedChanges: true,
    ));
  }

  void _onDeleteLine(DeleteLine event, Emitter<EditorBlocState> emit) {
    if (state.editorState.isLocked) return;

    final content = state.editorState.content;
    final lineNumber = event.lineNumber ??
        TextUtilsExtension.getCurrentLineNumber(content, state.editorState.cursorPosition);

    final newContent = TextUtilsExtension.deleteLine(content, lineNumber);

    // 计算新光标位置
    final (lineStart, _) = TextUtilsExtension.getLineRange(content, lineNumber);
    final newCursorPos = lineStart.clamp(0, newContent.length);

    final action = EditAction.replace(0, content.length, content, newContent);

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: newContent,
        cursorPosition: newCursorPos,
        selectionStart: newCursorPos,
        selectionEnd: newCursorPos,
        isModified: true,
      ),
      undoStack: [...state.undoStack, action],
      redoStack: [],
      hasUnsavedChanges: true,
    ));
  }

  void _onDuplicateLine(DuplicateLine event, Emitter<EditorBlocState> emit) {
    if (state.editorState.isLocked) return;

    final content = state.editorState.content;
    final lineNumber = TextUtilsExtension.getCurrentLineNumber(content, state.editorState.cursorPosition);

    final newContent = TextUtilsExtension.duplicateLine(content, lineNumber);

    // 计算新光标位置（移动到复制行的开头）
    final (start, end) = TextUtilsExtension.getLineRange(newContent, lineNumber + 1);
    final newCursorPos = end + 1; // 移动到下一行末尾

    final action = EditAction.replace(0, content.length, content, newContent);

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: newContent,
        cursorPosition: newCursorPos.clamp(0, newContent.length),
        isModified: true,
      ),
      undoStack: [...state.undoStack, action],
      redoStack: [],
      hasUnsavedChanges: true,
    ));
  }

  void _onMoveLineUp(MoveLineUp event, Emitter<EditorBlocState> emit) {
    if (state.editorState.isLocked) return;

    final content = state.editorState.content;
    final lineNumber = TextUtilsExtension.getCurrentLineNumber(content, state.editorState.cursorPosition);

    if (lineNumber <= 0) return;

    final newContent = TextUtilsExtension.moveLine(content, lineNumber, true);

    final action = EditAction.replace(0, content.length, content, newContent);

    // 移动光标到上一行
    final newLineStart = content.lastIndexOf('\n', state.editorState.cursorPosition - 1);
    final offset = newLineStart == -1 ? 0 : state.editorState.cursorPosition - newLineStart - 1;
    final (targetStart, _) = TextUtilsExtension.getLineRange(newContent, lineNumber - 1);
    final newCursorPos = targetStart + offset;

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: newContent,
        cursorPosition: newCursorPos.clamp(0, newContent.length),
        isModified: true,
      ),
      undoStack: [...state.undoStack, action],
      redoStack: [],
      hasUnsavedChanges: true,
    ));
  }

  void _onMoveLineDown(MoveLineDown event, Emitter<EditorBlocState> emit) {
    if (state.editorState.isLocked) return;

    final content = state.editorState.content;
    final lineNumber = TextUtilsExtension.getCurrentLineNumber(content, state.editorState.cursorPosition);
    final totalLines = TextUtils.countLines(content);

    if (lineNumber >= totalLines - 1) return;

    final newContent = TextUtilsExtension.moveLine(content, lineNumber, false);

    final action = EditAction.replace(0, content.length, content, newContent);

    // 移动光标到下一行
    final (currentStart, _) = TextUtilsExtension.getLineRange(content, lineNumber);
    final offset = state.editorState.cursorPosition - currentStart;
    final (targetStart, _) = TextUtilsExtension.getLineRange(newContent, lineNumber + 1);
    final newCursorPos = targetStart + offset;

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: newContent,
        cursorPosition: newCursorPos.clamp(0, newContent.length),
        isModified: true,
      ),
      undoStack: [...state.undoStack, action],
      redoStack: [],
      hasUnsavedChanges: true,
    ));
  }

  void _onToUpperCase(ToUpperCase event, Emitter<EditorBlocState> emit) {
    if (state.editorState.isLocked) return;
    if (!state.editorState.hasSelection) return;

    final content = state.editorState.content;
    final start = state.editorState.selectionStart;
    final end = state.editorState.selectionEnd;
    final selectedText = content.substring(start, end).toUpperCase();

    final newContent = content.substring(0, start) + selectedText + content.substring(end);

    final action = EditAction.replace(start, end, content.substring(start, end), selectedText);

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: newContent,
        isModified: true,
      ),
      undoStack: [...state.undoStack, action],
      redoStack: [],
      hasUnsavedChanges: true,
    ));
  }

  void _onToLowerCase(ToLowerCase event, Emitter<EditorBlocState> emit) {
    if (state.editorState.isLocked) return;
    if (!state.editorState.hasSelection) return;

    final content = state.editorState.content;
    final start = state.editorState.selectionStart;
    final end = state.editorState.selectionEnd;
    final selectedText = content.substring(start, end).toLowerCase();

    final newContent = content.substring(0, start) + selectedText + content.substring(end);

    final action = EditAction.replace(start, end, content.substring(start, end), selectedText);

    emit(state.copyWith(
      editorState: state.editorState.copyWith(
        content: newContent,
        isModified: true,
      ),
      undoStack: [...state.undoStack, action],
      redoStack: [],
      hasUnsavedChanges: true,
    ));
  }

  void _autoCache() {
    _autoCacheTimer?.cancel();
    _autoCacheTimer = Timer(
      const Duration(seconds: AppConstants.cacheSaveInterval),
      () {
        _editorRepository.saveCache(state.editorState);
      },
    );
  }

  /// 设置自动保存
  void _setupAutoSave() {
    _autoSaveTimer?.cancel();

    if (!state.hasUnsavedChanges || state.editorState.filePath == null) {
      return;
    }

    final settings = _settingsRepository.currentSettings;
    if (!settings.autoSaveEnabled) {
      return;
    }

    _autoSaveTimer = Timer(
      Duration(seconds: settings.autoSaveInterval),
      () async {
        if (state.hasUnsavedChanges && state.editorState.filePath != null) {
          await _fileRepository.saveFile(
            state.editorState.filePath!,
            state.editorState.content,
            encoding: state.editorState.encoding,
          );
          // 不需要 emit，因为状态不变，只是静默保存
        }
      },
    );
  }

  @override
  Future<void> close() {
    _autoCacheTimer?.cancel();
    _autoSaveTimer?.cancel();
    return super.close();
  }
}
