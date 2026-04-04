/// 文本工具类
class TextUtils {
  TextUtils._();

  /// 统计字符数
  static int countCharacters(String text) {
    return text.length;
  }

  /// 统计字数（中英文混合）
  static int countWords(String text) {
    if (text.isEmpty) return 0;

    // 英文单词数
    final englishWords = RegExp(r'[a-zA-Z]+');
    final englishCount = englishWords.allMatches(text).length;

    // 中文字符数
    final chineseChars = RegExp(r'[\u4e00-\u9fa5]');
    final chineseCount = chineseChars.allMatches(text).length;

    // 其他语言字符（日文、韩文等）
    final otherChars = RegExp(r'[\u3040-\u309F\u30A0-\u30FF\uAC00-\uD7AF]');
    final otherCount = otherChars.allMatches(text).length;

    return englishCount + chineseCount + otherCount;
  }

  /// 统计行数
  static int countLines(String text) {
    if (text.isEmpty) return 0;
    return text.split('\n').length;
  }

  /// 统计段落数
  static int countParagraphs(String text) {
    if (text.isEmpty) return 0;
    final paragraphs = text.split(RegExp(r'\n\s*\n'));
    return paragraphs.where((p) => p.trim().isNotEmpty).length;
  }

  /// 格式化统计信息
  static String formatStats(String text) {
    final chars = countCharacters(text);
    final words = countWords(text);
    final lines = countLines(text);
    return '字符: $chars | 字数: $words | 行数: $lines';
  }

  /// 查找所有匹配位置
  static List<MatchResult> findAll(
    String text,
    String pattern, {
    bool caseSensitive = false,
    bool wholeWord = false,
  }) {
    if (pattern.isEmpty || text.isEmpty) {
      return [];
    }

    String searchPattern = pattern;
    if (wholeWord) {
      searchPattern = r'\b' + RegExp.escape(pattern) + r'\b';
    }

    final regex = RegExp(
      searchPattern,
      caseSensitive: caseSensitive,
    );

    return regex.allMatches(text).map((match) {
      return MatchResult(
        start: match.start,
        end: match.end,
        text: match.group(0)!,
      );
    }).toList();
  }

  /// 替换所有匹配
  static String replaceAll(
    String text,
    String pattern,
    String replacement, {
    bool caseSensitive = false,
    bool wholeWord = false,
  }) {
    if (pattern.isEmpty) return text;

    String searchPattern = pattern;
    if (wholeWord) {
      searchPattern = r'\b' + RegExp.escape(pattern) + r'\b';
    }

    final regex = RegExp(
      searchPattern,
      caseSensitive: caseSensitive,
    );

    return text.replaceAll(regex, replacement);
  }
}

/// 匹配结果
class MatchResult {
  final int start;
  final int end;
  final String text;

  const MatchResult({
    required this.start,
    required this.end,
    required this.text,
  });
}

/// 行列位置
class LineColumn {
  final int line;
  final int column;

  const LineColumn({required this.line, required this.column});
}

/// 文本工具类扩展
extension TextUtilsExtension on TextUtils {
  /// 缩进选中区域
  static String indentSelection(String text, int start, int end, String indent) {
    if (start == end) {
      // 无选区，在当前行首添加缩进
      final lineStart = text.lastIndexOf('\n', start - 1) + 1;
      return text.substring(0, lineStart) + indent + text.substring(lineStart);
    }

    // 找到选区开始行的行首
    final lineStart = text.lastIndexOf('\n', start - 1) + 1;
    final selected = text.substring(start, end);
    final after = text.substring(end);
    final beforeLine = text.substring(lineStart, start);

    // 缩进所有完整行
    final lines = selected.split('\n');
    final indentedLines = lines.map((line) => indent + line).join('\n');

    return text.substring(0, lineStart) + beforeLine + indentedLines + after;
  }

  /// 取消缩进选中区域
  static String unindentSelection(String text, int start, int end, String indent) {
    if (start == end) {
      // 无选区，移除当前行的缩进
      final lineStart = text.lastIndexOf('\n', start - 1) + 1;
      final lineEnd = text.indexOf('\n', start);
      final lineText = text.substring(lineStart, lineEnd == -1 ? text.length : lineEnd);

      String newLine = lineText;
      if (lineText.startsWith(indent)) {
        newLine = lineText.substring(indent.length);
      } else if (lineText.startsWith('  ')) {
        newLine = lineText.substring(2);
      } else if (lineText.startsWith('\t')) {
        newLine = lineText.substring(1);
      }

      return text.substring(0, lineStart) + newLine + text.substring(lineStart + lineText.length);
    }

    // 有选区时，取消所有选中行的缩进
    final lineStart = text.lastIndexOf('\n', start - 1) + 1;
    final lineEnd = text.indexOf('\n', end);
    final actualEnd = lineEnd == -1 ? text.length : lineEnd;
    final selectedLines = text.substring(lineStart, actualEnd);

    final lines = selectedLines.split('\n');
    final unindentedLines = lines.map((line) {
      if (line.startsWith(indent)) {
        return line.substring(indent.length);
      } else if (line.startsWith('  ')) {
        return line.substring(2);
      } else if (line.startsWith('\t')) {
        return line.substring(1);
      }
      return line;
    }).join('\n');

    return text.substring(0, lineStart) + unindentedLines + text.substring(actualEnd);
  }

  /// 获取指定位置的行号和列号
  static LineColumn getLineColumn(String text, int position) {
    if (position <= 0) return const LineColumn(line: 1, column: 1);

    final lines = text.substring(0, position).split('\n');
    return LineColumn(
      line: lines.length,
      column: lines.last.length + 1,
    );
  }

  /// 获取指定行的起始和结束位置
  static (int start, int end) getLineRange(String text, int lineNumber) {
    final lines = text.split('\n');
    if (lineNumber < 0 || lineNumber >= lines.length) {
      return (0, 0);
    }

    int start = 0;
    for (int i = 0; i < lineNumber; i++) {
      start += lines[i].length + 1;
    }
    int end = start + lines[lineNumber].length;
    return (start, end);
  }

  /// 根据光标位置获取当前行号
  static int getCurrentLineNumber(String text, int cursorPosition) {
    if (cursorPosition <= 0) return 0;

    int lineNumber = 0;
    int pos = 0;
    for (int i = 0; i < text.length && pos < cursorPosition; i++) {
      if (text[i] == '\n') {
        lineNumber++;
      }
      pos++;
    }
    return lineNumber;
  }

  /// 移动行
  static String moveLine(String text, int lineNumber, bool up) {
    final lines = text.split('\n');
    if (lines.length <= 1) return text;

    if (up && lineNumber > 0) {
      final temp = lines[lineNumber - 1];
      lines[lineNumber - 1] = lines[lineNumber];
      lines[lineNumber] = temp;
    } else if (!up && lineNumber < lines.length - 1) {
      final temp = lines[lineNumber + 1];
      lines[lineNumber + 1] = lines[lineNumber];
      lines[lineNumber] = temp;
    }
    return lines.join('\n');
  }

  /// 删除指定行
  static String deleteLine(String text, int lineNumber) {
    final lines = text.split('\n');
    if (lineNumber < 0 || lineNumber >= lines.length) return text;

    lines.removeAt(lineNumber);
    return lines.isEmpty ? '' : lines.join('\n');
  }

  /// 复制指定行（在下方插入）
  static String duplicateLine(String text, int lineNumber) {
    final lines = text.split('\n');
    if (lineNumber < 0 || lineNumber >= lines.length) return text;

    lines.insert(lineNumber + 1, lines[lineNumber]);
    return lines.join('\n');
  }
}
