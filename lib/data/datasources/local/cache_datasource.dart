import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../domain/domain.dart';

/// 缓存数据源
class CacheDataSource {
  static const String _editorCacheKey = 'editor_cache';
  static const String _undoStackKey = 'undo_stack_';
  static const String _redoStackKey = 'redo_stack_';
  static const String _settingsKey = 'app_settings';

  final SharedPreferences _prefs;

  CacheDataSource(this._prefs);

  /// 保存编辑器缓存
  Future<void> saveEditorCache(EditorState state) async {
    final json = _editorStateToJson(state);
    await _prefs.setString(_editorCacheKey, jsonEncode(json));
  }

  /// 加载编辑器缓存
  EditorState? loadEditorCache() {
    final json = _prefs.getString(_editorCacheKey);
    if (json == null) return null;
    return _editorStateFromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  /// 清除编辑器缓存
  Future<void> clearEditorCache() async {
    await _prefs.remove(_editorCacheKey);
  }

  /// 保存撤销栈
  Future<void> saveUndoStack(
    String filePath,
    List<EditAction> stack,
  ) async {
    final key = _undoStackKey + filePath.hashCode.toString();
    final json = stack.map(_editActionToJson).toList();
    await _prefs.setString(key, jsonEncode(json));
  }

  /// 加载撤销栈
  List<EditAction>? loadUndoStack(String filePath) {
    final key = _undoStackKey + filePath.hashCode.toString();
    final json = _prefs.getString(key);
    if (json == null) return null;
    final list = jsonDecode(json) as List;
    return list.cast<Map<String, dynamic>>().map(_editActionFromJson).toList();
  }

  /// 保存重做栈
  Future<void> saveRedoStack(
    String filePath,
    List<EditAction> stack,
  ) async {
    final key = _redoStackKey + filePath.hashCode.toString();
    final json = stack.map(_editActionToJson).toList();
    await _prefs.setString(key, jsonEncode(json));
  }

  /// 加载重做栈
  List<EditAction>? loadRedoStack(String filePath) {
    final key = _redoStackKey + filePath.hashCode.toString();
    final json = _prefs.getString(key);
    if (json == null) return null;
    final list = jsonDecode(json) as List;
    return list.cast<Map<String, dynamic>>().map(_editActionFromJson).toList();
  }

  /// 保存设置
  Future<void> saveSettings(AppSettings settings) async {
    final json = _settingsToJson(settings);
    await _prefs.setString(_settingsKey, jsonEncode(json));
  }

  /// 加载设置
  AppSettings? loadSettings() {
    final json = _prefs.getString(_settingsKey);
    if (json == null) return null;
    return _settingsFromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  // JSON 转换方法
  Map<String, dynamic> _editorStateToJson(EditorState state) {
    return {
      'filePath': state.filePath,
      'fileName': state.fileName,
      'content': state.content,
      'fileType': state.fileType.index,
      'viewMode': state.viewMode.index,
      'encoding': state.encoding,
      'isModified': state.isModified,
      'cursorPosition': state.cursorPosition,
      'selectionStart': state.selectionStart,
      'selectionEnd': state.selectionEnd,
      'showLineNumbers': state.showLineNumbers,
      'wordWrap': state.wordWrap,
      'isLocked': state.isLocked,
    };
  }

  EditorState _editorStateFromJson(Map<String, dynamic> json) {
    return EditorState(
      filePath: json['filePath'] as String?,
      fileName: json['fileName'] as String? ?? '未命名',
      content: json['content'] as String? ?? '',
      fileType: FileType.values[json['fileType'] as int? ?? 2],
      viewMode: EditorViewMode.values[json['viewMode'] as int? ?? 0],
      encoding: json['encoding'] as String? ?? 'UTF-8',
      isModified: json['isModified'] as bool? ?? false,
      cursorPosition: json['cursorPosition'] as int? ?? 0,
      selectionStart: json['selectionStart'] as int? ?? 0,
      selectionEnd: json['selectionEnd'] as int? ?? 0,
      showLineNumbers: json['showLineNumbers'] as bool? ?? true,
      wordWrap: json['wordWrap'] as bool? ?? true,
      isLocked: json['isLocked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> _editActionToJson(EditAction action) {
    return {
      'type': action.type.index,
      'start': action.start,
      'end': action.end,
      'oldText': action.oldText,
      'newText': action.newText,
    };
  }

  EditAction _editActionFromJson(Map<String, dynamic> json) {
    return EditAction(
      type: EditActionType.values[json['type'] as int],
      start: json['start'] as int,
      end: json['end'] as int,
      oldText: json['oldText'] as String,
      newText: json['newText'] as String,
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> _settingsToJson(AppSettings settings) {
    return {
      'themeMode': settings.themeMode.index,
      'followSystemTheme': settings.followSystemTheme,
      'fontSize': settings.fontSize,
      'fontFamily': settings.fontFamily,
      'lineHeight': settings.lineHeight,
      'pagePadding': settings.pagePadding,
      'autoSaveInterval': settings.autoSaveInterval,
      'autoSaveEnabled': settings.autoSaveEnabled,
      'showLineNumbers': settings.showLineNumbers,
      'wordWrap': settings.wordWrap,
      'tabSize': settings.tabSize,
      'handMode': settings.handMode.index,
      'splitRatio': settings.splitRatio,
    };
  }

  AppSettings _settingsFromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: ThemeMode.values[json['themeMode'] as int? ?? 0],
      followSystemTheme: json['followSystemTheme'] as bool? ?? true,
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 16.0,
      fontFamily: json['fontFamily'] as String? ?? 'JetBrainsMono',
      lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 1.6,
      pagePadding: (json['pagePadding'] as num?)?.toDouble() ?? 16.0,
      autoSaveInterval: json['autoSaveInterval'] as int? ?? 30,
      autoSaveEnabled: json['autoSaveEnabled'] as bool? ?? true,
      showLineNumbers: json['showLineNumbers'] as bool? ?? true,
      wordWrap: json['wordWrap'] as bool? ?? true,
      tabSize: json['tabSize'] as int? ?? 4,
      handMode: HandMode.values[json['handMode'] as int? ?? 1],
      splitRatio: json['splitRatio'] as int? ?? 50,
    );
  }
}
