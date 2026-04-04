import 'package:flutter/material.dart';
import '../../domain/domain.dart';
import '../../presentation/widgets/touch_toolbar.dart';

/// 字数统计插件
class WordCountPlugin extends Plugin implements ToolbarPlugin {
  PluginState _state = PluginState.uninitialized;

  @override
  String get id => 'com.nodex.word_count';

  @override
  String get name => '字数统计';

  @override
  String get description => '显示文档字数统计信息，包括字符数、词数、行数等';

  @override
  String get version => '1.0.0';

  @override
  String get author => 'Nodex Team';

  @override
  IconData get icon => Icons.format_list_numbered;

  @override
  PluginState get state => _state;

  @override
  bool get isEnabled => _state == PluginState.active;

  @override
  ToolbarSection get section => ToolbarSection.tools;

  @override
  Future<void> initialize(PluginContext context) async {
    _state = PluginState.initialized;
  }

  @override
  Future<void> activate(PluginContext context) async {
    _state = PluginState.active;
  }

  @override
  Future<void> deactivate(PluginContext context) async {
    _state = PluginState.initialized;
  }

  @override
  Future<void> dispose() async {
    _state = PluginState.disposed;
  }

  @override
  List<ToolbarAction> getToolbarActions(PluginContext context) {
    return [
      ToolbarAction(
        icon: Icons.calculate_outlined,
        label: '统计',
        onTap: () => _showWordCount(context),
      ),
    ];
  }

  @override
  bool shouldShowFor(FileType fileType) => true;

  void _showWordCount(PluginContext context) {
    final content = context.content;
    final chars = content.length;
    final charsNoSpaces = content.replaceAll(RegExp(r'\s'), '').length;
    final words = content
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    final lines = content.split('\n').length;

    // 中文字符数
    final chineseChars = content.replaceAll(RegExp(r'[^\u4e00-\u9fa5]'), '').length;

    context.showMessage(
      '字符: $chars | 无空格: $charsNoSpaces | 中文: $chineseChars | 词: $words | 行: $lines',
    );
  }
}
