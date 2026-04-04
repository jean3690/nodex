import 'package:flutter/material.dart';
import 'plugin.dart';

/// 编辑器主题样式
class EditorThemeStyles {
  final TextStyle defaultStyle;
  final TextStyle? lineNumberStyle;
  final TextStyle? keywordStyle;
  final TextStyle? stringStyle;
  final TextStyle? commentStyle;
  final Color? backgroundColor;
  final Color? selectionColor;
  final Color? cursorColor;

  const EditorThemeStyles({
    required this.defaultStyle,
    this.lineNumberStyle,
    this.keywordStyle,
    this.stringStyle,
    this.commentStyle,
    this.backgroundColor,
    this.selectionColor,
    this.cursorColor,
  });
}

/// 主题插件接口
abstract class ThemePlugin implements Plugin {
  /// 浅色主题
  ThemeData get lightTheme;

  /// 深色主题
  ThemeData get darkTheme;

  /// 浅色编辑器样式
  EditorThemeStyles get lightEditorStyles;

  /// 深色编辑器样式
  EditorThemeStyles get darkEditorStyles;

  /// 预览颜色
  List<Color> get previewColors;

  /// 分类
  String get category => '自定义';
}
