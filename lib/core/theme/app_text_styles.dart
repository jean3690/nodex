import 'package:flutter/material.dart';
import 'app_colors.dart';

/// 应用文本样式
class AppTextStyles {
  AppTextStyles._();

  // 标题样式
  static TextStyle heading1(BuildContext context) => TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onSurface,
      );

  static TextStyle heading2(BuildContext context) => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onSurface,
      );

  static TextStyle heading3(BuildContext context) => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface,
      );

  // 正文样式
  static TextStyle body(BuildContext context) => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: Theme.of(context).colorScheme.onSurface,
      );

  static TextStyle bodySecondary(BuildContext context) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: Theme.of(context).brightness == Brightness.light
            ? AppColors.lightTextSecondary
            : AppColors.darkTextSecondary,
      );

  static TextStyle caption(BuildContext context) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: Theme.of(context).brightness == Brightness.light
            ? AppColors.lightTextSecondary
            : AppColors.darkTextSecondary,
      );

  // 编辑器样式
  static const TextStyle editor = TextStyle(
    fontSize: 16,
    fontFamily: 'JetBrainsMono',
    height: 1.6,
  );

  static const TextStyle editorBold = TextStyle(
    fontSize: 16,
    fontFamily: 'JetBrainsMono',
    fontWeight: FontWeight.bold,
    height: 1.6,
  );

  static const TextStyle lineNumber = TextStyle(
    fontSize: 14,
    fontFamily: 'JetBrainsMono',
    color: AppColors.lineNumber,
  );

  // 文件名样式
  static TextStyle fileName(BuildContext context) => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: Theme.of(context).colorScheme.onSurface,
      );

  static TextStyle filePath(BuildContext context) => TextStyle(
        fontSize: 12,
        color: Theme.of(context).brightness == Brightness.light
            ? AppColors.lightTextSecondary
            : AppColors.darkTextSecondary,
      );

  // 工具栏按钮样式
  static const TextStyle toolbarButton = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  // Markdown 预览样式
  static TextStyle markdownBody(BuildContext context) => TextStyle(
        fontSize: 16,
        height: 1.8,
        color: Theme.of(context).colorScheme.onSurface,
      );

  // LaTeX 公式样式
  static const TextStyle latexFormula = TextStyle(
    fontSize: 18,
    height: 1.5,
  );
}
