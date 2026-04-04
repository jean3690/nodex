import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// 应用设置实体
class AppSettings extends Equatable {
  final ThemeMode themeMode;
  final bool followSystemTheme;
  final double fontSize;
  final String fontFamily;
  final double lineHeight;
  final double pagePadding;
  final int autoSaveInterval;
  final bool autoSaveEnabled;
  final bool showLineNumbers;
  final bool wordWrap;
  final int tabSize;
  final HandMode handMode;
  final int splitRatio; // 双栏模式下编辑区占比 (0-100)

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.followSystemTheme = true,
    this.fontSize = 16.0,
    this.fontFamily = 'JetBrainsMono',
    this.lineHeight = 1.6,
    this.pagePadding = 16.0,
    this.autoSaveInterval = 30,
    this.autoSaveEnabled = true,
    this.showLineNumbers = true,
    this.wordWrap = true,
    this.tabSize = 4,
    this.handMode = HandMode.right,
    this.splitRatio = 50,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? followSystemTheme,
    double? fontSize,
    String? fontFamily,
    double? lineHeight,
    double? pagePadding,
    int? autoSaveInterval,
    bool? autoSaveEnabled,
    bool? showLineNumbers,
    bool? wordWrap,
    int? tabSize,
    HandMode? handMode,
    int? splitRatio,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      followSystemTheme: followSystemTheme ?? this.followSystemTheme,
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
      lineHeight: lineHeight ?? this.lineHeight,
      pagePadding: pagePadding ?? this.pagePadding,
      autoSaveInterval: autoSaveInterval ?? this.autoSaveInterval,
      autoSaveEnabled: autoSaveEnabled ?? this.autoSaveEnabled,
      showLineNumbers: showLineNumbers ?? this.showLineNumbers,
      wordWrap: wordWrap ?? this.wordWrap,
      tabSize: tabSize ?? this.tabSize,
      handMode: handMode ?? this.handMode,
      splitRatio: splitRatio ?? this.splitRatio,
    );
  }

  @override
  List<Object?> get props => [
        themeMode,
        followSystemTheme,
        fontSize,
        fontFamily,
        lineHeight,
        pagePadding,
        autoSaveInterval,
        autoSaveEnabled,
        showLineNumbers,
        wordWrap,
        tabSize,
        handMode,
        splitRatio,
      ];
}

/// 左右手模式
enum HandMode {
  left,
  right,
}
