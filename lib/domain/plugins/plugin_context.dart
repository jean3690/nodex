import '../entities/file_type.dart';

/// 插件上下文 - 提供给插件与编辑器交互的接口
abstract class PluginContext {
  /// 获取当前编辑器内容
  String get content;

  /// 获取当前文件类型
  FileType get fileType;

  /// 获取当前文件路径
  String? get filePath;

  /// 在光标位置插入文本
  void insertText(String text);

  /// 在指定位置插入文本
  void insertTextAt(String text, int position);

  /// 替换选中文本
  void replaceSelection(String text);

  /// 获取选中文本
  String? get selectedText;

  /// 获取光标位置
  int get cursorPosition;

  /// 设置光标位置
  void setCursorPosition(int position);

  /// 显示消息
  void showMessage(String message);

  /// 获取插件设置
  Map<String, dynamic> getSettings(String pluginId);

  /// 保存插件设置
  Future<void> saveSettings(String pluginId, Map<String, dynamic> settings);

  /// 更新编辑器内容
  void updateContent(String content);
}
