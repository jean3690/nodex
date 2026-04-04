import 'package:flutter/material.dart';
import 'plugin.dart';

/// 语法高亮主题
class SyntaxTheme {
  final String name;
  final Map<String, TextStyle> styles;
  final bool isDark;

  const SyntaxTheme({
    required this.name,
    required this.styles,
    this.isDark = false,
  });
}

/// 语法标记
class SyntaxToken {
  final int start;
  final int end;
  final String type;

  const SyntaxToken({
    required this.start,
    required this.end,
    required this.type,
  });
}

/// 语法高亮插件接口
abstract class SyntaxPlugin implements Plugin {
  /// 支持的文件扩展名
  Set<String> get fileExtensions;

  /// 语言名称
  String get languageName;

  /// 语法高亮模式
  Map<RegExp, TextStyle> get patterns;

  /// 浅色主题
  SyntaxTheme get lightTheme;

  /// 深色主题
  SyntaxTheme get darkTheme;

  /// 可选：自定义解析器
  List<SyntaxToken>? parse(String content) => null;
}
