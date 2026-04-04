import '../../domain/domain.dart';
import '../blocs/blocs.dart';

/// 编辑器插件上下文实现
class EditorPluginContext implements PluginContext {
  final EditorBloc _editorBloc;
  final PluginRepository _pluginRepository;
  final void Function(String message)? _showMessage;

  EditorPluginContext(
    this._editorBloc,
    this._pluginRepository, {
    void Function(String message)? showMessage,
  }) : _showMessage = showMessage;

  @override
  String get content => _editorBloc.state.editorState.content;

  @override
  FileType get fileType => _editorBloc.state.editorState.fileType;

  @override
  String? get filePath => _editorBloc.state.editorState.filePath;

  @override
  int get cursorPosition => _editorBloc.state.editorState.cursorPosition;

  @override
  String? get selectedText => _editorBloc.state.editorState.selectedText;

  @override
  void insertText(String text) {
    _editorBloc.add(InsertText(text, cursorPosition));
  }

  @override
  void insertTextAt(String text, int position) {
    _editorBloc.add(InsertText(text, position));
  }

  @override
  void replaceSelection(String text) {
    final state = _editorBloc.state.editorState;
    if (state.hasSelection) {
      final start = state.selectionStart < state.selectionEnd
          ? state.selectionStart
          : state.selectionEnd;
      final end = state.selectionStart < state.selectionEnd
          ? state.selectionEnd
          : state.selectionStart;
      // 删除选中内容并插入新文本
      final newContent = state.content.substring(0, start) +
          text +
          state.content.substring(end);
      _editorBloc.add(UpdateContent(newContent, cursorPosition: start + text.length));
    }
  }

  @override
  void setCursorPosition(int position) {
    final state = _editorBloc.state.editorState;
    _editorBloc.add(UpdateContent(
      state.content,
      cursorPosition: position,
    ));
  }

  @override
  void showMessage(String message) {
    _showMessage?.call(message);
  }

  @override
  Map<String, dynamic> getSettings(String pluginId) {
    return _pluginRepository.getPluginSettings(pluginId).values;
  }

  @override
  Future<void> saveSettings(
      String pluginId, Map<String, dynamic> settings) async {
    final current = _pluginRepository.getPluginSettings(pluginId);
    await _pluginRepository.savePluginSettings(
      current.copyWith(values: settings),
    );
  }

  @override
  void updateContent(String content) {
    _editorBloc.add(UpdateContent(content));
  }
}
