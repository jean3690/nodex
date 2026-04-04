import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;

/// 代码高亮 Markdown 预览
class HighlightMarkdown extends StatelessWidget {
  final String data;
  final bool selectable;
  final void Function(String, String?, String?)? onTapLink;
  final MarkdownStyleSheet? styleSheet;

  const HighlightMarkdown({
    super.key,
    required this.data,
    this.selectable = true,
    this.onTapLink,
    this.styleSheet,
  });

  @override
  Widget build(BuildContext context) {
    return MarkdownBody(
      data: data,
      selectable: selectable,
      onTapLink: onTapLink,
      styleSheet: styleSheet ?? _buildStyleSheet(context),
      builders: {
        'pre': _PreBlockBuilder(),
        'latex': _LatexElementBuilder(),
      },
      extensionSet: md.ExtensionSet(
        [
          ...md.ExtensionSet.gitHubWeb.blockSyntaxes,
          _LatexBlockSyntax(),
        ],
        [
          ...md.ExtensionSet.gitHubWeb.inlineSyntaxes,
          _LatexInlineSyntax(),
        ],
      ),
      sizedImageBuilder: (config) {
        return Image.network(
          config.uri.toString(),
          width: config.width,
          height: config.height,
          errorBuilder: (_, __, ___) => Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.broken_image, color: Theme.of(context).colorScheme.error),
                const SizedBox(width: 8),
                Text('图片加载失败', style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
            ),
          ),
        );
      },
    );
  }

  MarkdownStyleSheet _buildStyleSheet(BuildContext context) {
    final theme = Theme.of(context);
    return MarkdownStyleSheet(
      h1: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold, height: 1.3),
      h2: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, height: 1.3),
      h3: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600, height: 1.3),
      p: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
      code: theme.textTheme.bodySmall?.copyWith(
        fontFamily: 'JetBrainsMono',
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
      ),
      codeblockPadding: const EdgeInsets.all(16),
      codeblockDecoration: BoxDecoration(
        color: theme.brightness == Brightness.dark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      blockquote: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontStyle: FontStyle.italic,
      ),
      blockquoteDecoration: BoxDecoration(
        border: Border(left: BorderSide(color: theme.colorScheme.primary, width: 4)),
      ),
      blockquotePadding: const EdgeInsets.only(left: 16),
      tableHead: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
      tableBody: theme.textTheme.bodyMedium,
      tableBorder: TableBorder.all(color: theme.dividerColor, width: 1),
      tableCellsPadding: const EdgeInsets.all(8),
      listBullet: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary),
    );
  }
}

/// 预格式化块构建器
class _PreBlockBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    if (element.children == null || element.children!.isEmpty) return null;

    final firstChild = element.children!.first;
    if (firstChild is! md.Element || firstChild.tag != 'code') return null;

    final code = firstChild.textContent;
    String? language;
    final className = firstChild.attributes['class'];
    if (className != null && className.startsWith('language-')) {
      language = className.substring(9);
    }

    return _CodeBlockWidget(code: code, language: language);
  }
}

/// 支持的语言映射
const _languageMap = <String, String>{
  'javascript': 'javascript', 'js': 'javascript',
  'typescript': 'typescript', 'ts': 'typescript',
  'python': 'python', 'py': 'python',
  'java': 'java',
  'kotlin': 'kotlin', 'kt': 'kotlin',
  'dart': 'dart',
  'go': 'go',
  'rust': 'rust', 'rs': 'rust',
  'c': 'c',
  'cpp': 'cpp', 'c++': 'cpp',
  'csharp': 'csharp', 'c#': 'csharp',
  'swift': 'swift',
  'ruby': 'ruby', 'rb': 'ruby',
  'php': 'php',
  'bash': 'bash', 'sh': 'bash', 'shell': 'bash',
  'sql': 'sql',
  'json': 'json',
  'yaml': 'yaml', 'yml': 'yaml',
  'xml': 'xml',
  'html': 'html',
  'css': 'css',
  'markdown': 'markdown', 'md': 'markdown',
};

/// 代码块组件
class _CodeBlockWidget extends StatelessWidget {
  final String code;
  final String? language;

  const _CodeBlockWidget({required this.code, this.language});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final normalizedLang = _normalizeLanguage(language);
    final hasLanguage = normalizedLang != null;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasLanguage) _buildHeader(context, normalizedLang, isDark),
          _buildCodeContent(context, isDark, hasLanguage, normalizedLang),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String lang, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(
        children: [
          Text(lang, style: TextStyle(fontSize: 12, fontFamily: 'JetBrainsMono', color: isDark ? Colors.grey[400] : Colors.grey[700])),
          const Spacer(),
          InkWell(
            onTap: () => _copyCode(context),
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(Icons.copy, size: 16, color: isDark ? Colors.grey[400] : Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeContent(BuildContext context, bool isDark, bool hasLanguage, String? lang) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: hasLanguage
          ? HighlightView(
              code,
              language: lang!,
              theme: isDark ? _darkTheme : _lightTheme,
              padding: const EdgeInsets.all(16),
              textStyle: const TextStyle(fontFamily: 'JetBrainsMono', fontSize: 14, height: 1.5),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Text(code, style: TextStyle(fontFamily: 'JetBrainsMono', fontSize: 14, height: 1.5, color: isDark ? Colors.white : Colors.black87)),
            ),
    );
  }

  String? _normalizeLanguage(String? lang) {
    if (lang == null) return null;
    return _languageMap[lang.toLowerCase()];
  }

  void _copyCode(BuildContext context) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('代码已复制'), duration: Duration(seconds: 1), behavior: SnackBarBehavior.floating),
    );
  }
}

/// 暗色主题
final _darkTheme = {
  'root': const TextStyle(backgroundColor: Color(0xFF1E1E1E), color: Color(0xFFD4D4D4)),
  'comment': const TextStyle(color: Color(0xFF6A9955)),
  'keyword': const TextStyle(color: Color(0xFF569CD6)),
  'number': const TextStyle(color: Color(0xFFB5CEA8)),
  'string': const TextStyle(color: Color(0xFFCE9178)),
  'variable': const TextStyle(color: Color(0xFF9CDCFE)),
  'type': const TextStyle(color: Color(0xFF4EC9B0)),
  'title': const TextStyle(color: Color(0xFFDCDCAA)),
  'function': const TextStyle(color: Color(0xFFDCDCAA)),
  'emphasis': const TextStyle(fontStyle: FontStyle.italic),
  'strong': const TextStyle(fontWeight: FontWeight.bold),
};

/// 亮色主题
final _lightTheme = {
  'root': const TextStyle(backgroundColor: Color(0xFFF5F5F5), color: Color(0xFF333333)),
  'comment': const TextStyle(color: Color(0xFF6A9955)),
  'keyword': const TextStyle(color: Color(0xFF0000FF)),
  'number': const TextStyle(color: Color(0xFF098658)),
  'string': const TextStyle(color: Color(0xFFA31515)),
  'variable': const TextStyle(color: Color(0xFF001080)),
  'type': const TextStyle(color: Color(0xFF267F99)),
  'title': const TextStyle(color: Color(0xFF795E26)),
  'function': const TextStyle(color: Color(0xFF795E26)),
  'emphasis': const TextStyle(fontStyle: FontStyle.italic),
  'strong': const TextStyle(fontWeight: FontWeight.bold),
};

/// LaTeX 块级语法 ($$...$$)
class _LatexBlockSyntax extends md.BlockSyntax {
  @override
  RegExp get pattern => RegExp(r'^\$\$\s*$');

  @override
  md.Node parse(md.BlockParser parser) {
    parser.advance();
    final lines = <String>[];

    while (!parser.isDone) {
      final line = parser.current.content;
      if (RegExp(r'^\$\$\s*$').hasMatch(line)) {
        parser.advance();
        break;
      }
      lines.add(line);
      parser.advance();
    }

    return md.Element('latex', [
      md.Text(lines.join('\n')),
    ]);
  }
}

/// LaTeX 行内语法 ($...$)
class _LatexInlineSyntax extends md.InlineSyntax {
  _LatexInlineSyntax() : super(r'\$(.+?)\$');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final latex = match.group(1)!;
    final el = md.Element('latex', [md.Text(latex)]);
    parser.addNode(el);
    return true;
  }
}

/// LaTeX 元素构建器
class _LatexElementBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final latex = element.textContent;
    if (latex.isEmpty) return null;

    return Math.tex(
      latex,
      mathStyle: MathStyle.display,
      textStyle: preferredStyle?.copyWith(fontSize: 16),
      onErrorFallback: (error) {
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.red.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text('公式错误', style: TextStyle(color: Colors.red[700], fontSize: 14)),
        );
      },
    );
  }
}
