import '../../domain/entities/file_type.dart';

/// 导出格式枚举
enum ExportFormat {
  original,
  html,
  plainText,
}

/// 导出工具类
class ExportUtils {
  ExportUtils._();

  /// Markdown 转 HTML
  static String markdownToHtml(String markdown, {String? title}) {
    final lines = markdown.split('\n');
    final buffer = StringBuffer();

    for (var line in lines) {
      if (line.startsWith('###### ')) {
        buffer.write('<h6>${_escapeHtml(line.substring(7))}</h6>');
      } else if (line.startsWith('##### ')) {
        buffer.write('<h5>${_escapeHtml(line.substring(6))}</h5>');
      } else if (line.startsWith('#### ')) {
        buffer.write('<h4>${_escapeHtml(line.substring(5))}</h4>');
      } else if (line.startsWith('### ')) {
        buffer.write('<h3>${_escapeHtml(line.substring(4))}</h3>');
      } else if (line.startsWith('## ')) {
        buffer.write('<h2>${_escapeHtml(line.substring(3))}</h2>');
      } else if (line.startsWith('# ')) {
        buffer.write('<h1>${_escapeHtml(line.substring(2))}</h1>');
      } else if (line.trim() == '---' || line.trim() == '***') {
        buffer.write('<hr>');
      } else if (line.trim().isNotEmpty) {
        buffer.write('<p>${_processInline(line)}</p>');
      }
    }

    return '<!DOCTYPE html><html><head><meta charset="UTF-8"><title>${title ?? "Document"}</title></head><body>${buffer.toString()}</body></html>';
  }

  /// LaTeX 转 HTML
  static String latexToHtml(String latex, {String? title}) {
    final escaped = _escapeHtml(latex);
    return '<!DOCTYPE html><html><head><meta charset="UTF-8"><title>${title ?? "Document"}</title><script src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js"></script></head><body>$escaped</body></html>';
  }

  /// 获取支持的导出格式
  static List<ExportFormat> getSupportedFormats(FileType sourceType) {
    switch (sourceType) {
      case FileType.markdown:
      case FileType.latex:
        return [ExportFormat.original, ExportFormat.html, ExportFormat.plainText];
      default:
        return [ExportFormat.original, ExportFormat.plainText];
    }
  }

  /// 获取导出扩展名
  static String getExportExtension(ExportFormat format, FileType sourceType) {
    switch (format) {
      case ExportFormat.html:
        return '.html';
      case ExportFormat.plainText:
        return '.txt';
      case ExportFormat.original:
        return _getExtensionByType(sourceType);
    }
  }

  static String _processInline(String text) {
    return text
        .replaceAllMapped(RegExp(r'\*\*(.+?)\*\*'), (m) => '<strong>${m.group(1)}</strong>')
        .replaceAllMapped(RegExp(r'\*(.+?)\*'), (m) => '<em>${m.group(1)}</em>')
        .replaceAllMapped(RegExp(r'`(.+?)`'), (m) => '<code>${m.group(1)}</code>');
  }

  static String _escapeHtml(String text) {
    return text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
  }

  static String _getExtensionByType(FileType type) {
    switch (type) {
      case FileType.markdown:
        return '.md';
      case FileType.latex:
        return '.tex';
      case FileType.html:
        return '.html';
      case FileType.xml:
        return '.xml';
      case FileType.json:
        return '.json';
      case FileType.yaml:
        return '.yaml';
      case FileType.csv:
        return '.csv';
      case FileType.log:
        return '.log';
      case FileType.config:
        return '.conf';
      case FileType.plainText:
        return '.txt';
    }
  }
}
