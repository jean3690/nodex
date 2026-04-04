import 'package:flutter/material.dart';

/// 应用颜色定义
class AppColors {
  AppColors._();

  // 主色
  static const Color primary = Color(0xFF2196F3);
  static const Color primaryDark = Color(0xFF1976D2);
  static const Color primaryLight = Color(0xFFBBDEFB);

  // 强调色
  static const Color accent = Color(0xFF4CAF50);

  // 文件类型颜色
  static const Color markdownColor = Color(0xFF42A5F5);
  static const Color latexColor = Color(0xFF66BB6A);
  static const Color textColor = Color(0xFFAB47BC);

  // 日间模式
  static const Color lightBackground = Color(0xFFFAFAFA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF212121);
  static const Color lightTextSecondary = Color(0xFF757575);
  static const Color lightDivider = Color(0xFFE0E0E0);

  // 深色模式
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkText = Color(0xFFE0E0E0);
  static const Color darkTextSecondary = Color(0xFF9E9E9E);
  static const Color darkDivider = Color(0xFF424242);

  // 编辑器颜色
  static const Color editorSelection = Color(0xFF90CAF9);
  static const Color editorCursor = Color(0xFF2196F3);
  static const Color lineNumber = Color(0xFF9E9E9E);

  // Markdown 语法高亮颜色
  static const Color mdHeading = Color(0xFFE91E63);
  static const Color mdBold = Color(0xFFFF5722);
  static const Color mdItalic = Color(0xFF9C27B0);
  static const Color mdLink = Color(0xFF2196F3);
  static const Color mdCode = Color(0xFF795548);
  static const Color mdQuote = Color(0xFF607D8B);
  static const Color mdList = Color(0xFF4CAF50);

  // LaTeX 语法颜色
  static const Color latexKeyword = Color(0xFF00BCD4);
  static const Color latexSymbol = Color(0xFFFF9800);

  // 状态颜色
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // 收藏星星颜色
  static const Color favorite = Color(0xFFFFC107);
}
