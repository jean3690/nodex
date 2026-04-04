import 'package:flutter/material.dart';
import '../../domain/domain.dart';

/// Python 语法高亮插件
class PythonSyntaxPlugin extends Plugin implements SyntaxPlugin {
  PluginState _state = PluginState.uninitialized;

  @override
  String get id => 'com.nodex.python_syntax';

  @override
  String get name => 'Python 语法高亮';

  @override
  String get description => '提供 Python 代码语法高亮支持';

  @override
  String get version => '1.0.0';

  @override
  String get author => 'Nodex Team';

  @override
  IconData get icon => Icons.code;

  @override
  Set<String> get fileExtensions => {'py', 'pyw', 'pyx'};

  @override
  String get languageName => 'Python';

  @override
  PluginState get state => _state;

  @override
  bool get isEnabled => _state == PluginState.active;

  @override
  Map<RegExp, TextStyle> get patterns => {
        // Keywords
        RegExp(
            r'\b(def|class|if|else|elif|for|while|try|except|finally|with|import|from|as|return|yield|raise|break|continue|pass|lambda|and|or|not|in|is|True|False|None|async|await)\b'):
            const TextStyle(color: Color(0xFF569CD6)),
        // Strings - single and double quoted
        RegExp(r"""('[^']*'|"[^"]*")"""):
            const TextStyle(color: Color(0xFFCE9178)),
        // Comments
        RegExp(r'(#.*)'): const TextStyle(color: Color(0xFF6A9955)),
        // Numbers
        RegExp(r'\b(\d+\.?\d*)\b'):
            const TextStyle(color: Color(0xFFB5CEA8)),
        // Functions
        RegExp(r'\b([a-zA-Z_][a-zA-Z0-9_]*)\s*(?=\()'):
            const TextStyle(color: Color(0xFFDCDCAA)),
        // Decorators
        RegExp(r'(@[a-zA-Z_][a-zA-Z0-9_]*)'):
            const TextStyle(color: Color(0xFFD7BA7D)),
      };

  @override
  SyntaxTheme get lightTheme => SyntaxTheme(
        name: 'Python Light',
        styles: {
          'keyword': const TextStyle(color: Color(0xFF0000FF)),
          'string': const TextStyle(color: Color(0xFFA31515)),
          'comment': const TextStyle(color: Color(0xFF008000)),
          'number': const TextStyle(color: Color(0xFF098658)),
        },
      );

  @override
  SyntaxTheme get darkTheme => SyntaxTheme(
        name: 'Python Dark',
        styles: {
          'keyword': const TextStyle(color: Color(0xFF569CD6)),
          'string': const TextStyle(color: Color(0xFFCE9178)),
          'comment': const TextStyle(color: Color(0xFF6A9955)),
          'number': const TextStyle(color: Color(0xFFB5CEA8)),
        },
        isDark: true,
      );

  @override
  List<SyntaxToken>? parse(String content) => null;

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
