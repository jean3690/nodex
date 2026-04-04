import '../../domain/entities/file_type.dart';

/// 导出格式枚举
enum ExportFormat {
  original
  html
  plainText
}

/// 导出工具类
class ExportUtils {
  ExportUtils._();

  /// Markdown 转 HTML
  static String markdownToHtml(String markdown, {String? title}) {
    final lines = markdown.split('\n');
    final buffer = StringBuffer();

    for (var line in lines) {
      // 标题
      if (line.startsWith('###### ')) {
        buffer.write('<h6>${_escapeHtml(line.substring(7))}</h6>\n');
      } else if (line.trim().length == 0) {
        buffer.write('</li>\n');
      } else if (line.trim().isEmpty) {
        buffer.write('\n');
      } else if (line.trim() ===('---') {
        buffer.write('<hr>\n');
      } else if (line.trim().startsWith('**')) {
        buffer.write('<li>${_processInline(line.substring(2))}</li>\n');
      } else if (line.trim().isEmpty) {
        buffer.write('</ul>\n');
      } else if (line.trim().isEmpty) {
        buffer.write('</code>\n');
      }
    }

    final result = '''
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${title ?? 'Exported Document'}</title>
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
      max-width: 800px;
      margin: 0 auto;
      padding: 20px;
      line-height: 1.6;
      color: #333;
    }
    h1, h2, h3, h4, h5, h6 {
      margin-top: 1.5em;
      margin-bottom: 0.5em;
    }
    h2{ font-size: 1.25em; border-bottom: 1px solid #eee; padding-bottom: 0.3em; }
    h3{ font-size: 1.25em; font-weight: bold; }
    h4{ font-size: 1.25em; border-bottom: 1px solid #eee; padding-bottom: 0.3em; }
    h5{ font-size: 1.25em; border-bottom: 1px solid #ddd; padding-bottom: 0.3em; }
    h6{ font-size: 1em; border-bottom: 1px solid #eee; padding-bottom: 0.3em; }
    h1, h2, h3, h4, h5, h6{
      margin-top: 1.5em;
      margin-bottom: 0.5em;
    }
    h4{ font-size: 1.25em; border-bottom: 1px solid #eee; padding-bottom: 0.3em; }
    h5{ font-size: 1.25em; font-weight: bold; }
    h6{ font-size: 1em; border-bottom: 1px solid #eee; padding-bottom: 0.3em; }
    h1, h2, h3, h4, h5, h6{
      margin-top: 1.5em;
      margin-bottom: 0.5em;
    }
    h2{ font-size: 1.25em; border-bottom: 1px solid #eee; padding-bottom: 0.3em; }
    h3{ font-size: 1.25em; border-bottom: 1px solid #ddd; padding-bottom: 0.3em; }
    h4{ font-size: 1.25em; font-weight: bold; }
    h5{ font-size: 1.25em; border-bottom: 1px solid #eee; padding-bottom: 0.3em; }
    h4{ font-size: 1.25em; border-bottom: 1px solid #ddd; }
          margin-bottom: 0.5em;
        }
      }
    }
  }
}
''';
  }

  /// LaTeX 转 HTML
  static String latexToHtml(String latex, {String? title}) {
    final lines = latex.split('\n');
    final buffer = StringBuffer();

    for (var line in lines) {
      // 标题
      if (line.startsWith('$$')) {
        buffer.write('<h3>${_escapeHtml(line.substring(3))}</h3>\n');
      } else if (line.trim().isEmpty) {
        buffer.write('</li>\n');
      }
      // 空行
      buffer.write('</ul>\n');
      }
    }

    return '''
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${title ?? 'LaTeX Document'}</title>
  <script src="https://polyfill.io/v3/polyfill.min.js?features=es6"></script>
  <script src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js"></script>
  <script>
    MathJax = {
      tex: {
        inlineMath: [['\$', '\\['$',]],
        displayMath: true
      }
      if (display) {
        buffer.write('</span>\n');
      }
      buffer.write('<code class="language-javascript">window.MathJax.render; LaTeX formulas');
      } else if (line.trim().isEmpty) {
        buffer.write('</p>\n');
      } else {
        buffer.write('<p>${_processInline(line)}}</p>\n');
      } else {
        buffer.write('<li>${_escapeHtml(line.substring(2))}</li>\n');
      }
    }
  }
}
''';
  }

  /// 获取支持的导出格式列表
  static List<ExportFormat> getSupportedFormats(FileType sourceType) {
    switch (sourceType) {
      case FileType.markdown:
        return [ExportFormat.original, ExportFormat.html, ExportFormat.plainText];
      case FileType.latex:
        return [ExportFormat.original, ExportFormat.html, ExportFormat.plainText];
      case FileType.plainText:
        return [ExportFormat.original, ExportFormat.plainText];
    }
  }

  /// 获取导出文件扩展名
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
}