import 'package:flutter/material.dart';
import '../../domain/domain.dart';

/// Monokai 主题插件
class MonokaiThemePlugin extends Plugin implements ThemePlugin {
  PluginState _state = PluginState.uninitialized;

  static const _bgColor = Color(0xFF272822);
  static const _fgColor = Color(0xFFF8F8F2);
  static const _keywordColor = Color(0xFFF92672);
  static const _stringColor = Color(0xFFE6DB74);
  static const _commentColor = Color(0xFF75715E);
  static const _numberColor = Color(0xFFAE81FF);
  static const _functionColor = Color(0xFFA6E22E);

  @override
  String get id => 'com.nodex.monokai_theme';

  @override
  String get name => 'Monokai 主题';

  @override
  String get description => '经典的 Monokai 配色主题';

  @override
  String get version => '1.0.0';

  @override
  String get author => 'Nodex Team';

  @override
  IconData get icon => Icons.palette;

  @override
  String get category => '经典';

  @override
  PluginState get state => _state;

  @override
  bool get isEnabled => _state == PluginState.active;

  @override
  ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _bgColor,
        colorScheme: ColorScheme.dark(
          primary: _keywordColor,
          surface: _bgColor,
          onSurface: _fgColor,
          secondary: _functionColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _bgColor,
          foregroundColor: _fgColor,
        ),
        cardTheme: CardThemeData(
          color: _bgColor.withValues(alpha: 0.8),
        ),
      );

  @override
  ThemeData get lightTheme => darkTheme; // Monokai 只有深色主题

  @override
  EditorThemeStyles get darkEditorStyles => EditorThemeStyles(
        defaultStyle: const TextStyle(color: _fgColor, fontSize: 16),
        keywordStyle: const TextStyle(color: _keywordColor),
        stringStyle: const TextStyle(color: _stringColor),
        commentStyle: const TextStyle(color: _commentColor),
        backgroundColor: _bgColor,
        cursorColor: _fgColor,
        selectionColor: _fgColor.withValues(alpha: 0.3),
      );

  @override
  EditorThemeStyles get lightEditorStyles => darkEditorStyles;

  @override
  List<Color> get previewColors => [
        _bgColor,
        _fgColor,
        _keywordColor,
        _stringColor,
        _commentColor,
        _numberColor,
      ];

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
}
