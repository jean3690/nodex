import '../../domain/domain.dart';
import 'word_count_plugin.dart';
import 'python_syntax_plugin.dart';
import 'monokai_theme_plugin.dart';

/// 内置插件列表
final List<Plugin> builtInPlugins = [
  WordCountPlugin(),
  PythonSyntaxPlugin(),
  MonokaiThemePlugin(),
];
