/// 应用核心常量定义
class AppConstants {
  AppConstants._();

  // 应用信息
  static const String appName = 'Nodex';
  static const String appVersion = '1.0.0';

  // 文件扩展名
  static const String mdExtension = '.md';
  static const String texExtension = '.tex';
  static const String txtExtension = '.txt';
  static const String htmlExtension = '.html';
  static const String htmExtension = '.htm';
  static const String xmlExtension = '.xml';
  static const String jsonExtension = '.json';
  static const String yamlExtension = '.yaml';
  static const String ymlExtension = '.yml';
  static const String csvExtension = '.csv';
  static const String logExtension = '.log';
  static const String iniExtension = '.ini';
  static const String cfgExtension = '.cfg';
  static const String confExtension = '.conf';

  // 支持的文件类型
  static const List<String> supportedExtensions = [
    mdExtension,
    texExtension,
    txtExtension,
    htmlExtension,
    htmExtension,
    xmlExtension,
    jsonExtension,
    yamlExtension,
    ymlExtension,
    csvExtension,
    logExtension,
    iniExtension,
    cfgExtension,
    confExtension,
  ];

  // 编码类型
  static const String utf8 = 'UTF-8';
  static const String utf8Bom = 'UTF-8-BOM';
  static const String gbk = 'GBK';
  static const String gb2312 = 'GB2312';
  static const String iso88591 = 'ISO-8859-1';
  static const String big5 = 'BIG5';
  static const String shiftJis = 'SHIFT-JIS';
  static const String eucKr = 'EUC-KR';
  static const String windows1252 = 'WINDOWS-1252';
  static const String utf16le = 'UTF-16LE';
  static const String utf16be = 'UTF-16BE';

  static const List<String> supportedEncodings = [
    utf8,
    utf8Bom,
    gbk,
    gb2312,
    big5,
    shiftJis,
    eucKr,
    iso88591,
    windows1252,
    utf16le,
    utf16be,
  ];

  // 自动保存间隔（秒）
  static const int defaultAutoSaveInterval = 30;

  // 缓存保存间隔（秒）
  static const int cacheSaveInterval = 30;

  // 最大撤销步数
  static const int maxUndoSteps = -1; // -1 表示无限制

  // 触控热区最小尺寸 (dp)
  static const double minTouchTargetSize = 44.0;

  // 触控热区最小间距 (dp)
  static const double minTouchTargetSpacing = 8.0;

  // 舒适触控区比例（屏幕底部 1/3）
  static const double comfortTouchZoneRatio = 1 / 3;

  // 默认字体大小
  static const double defaultFontSize = 16.0;

  // 默认行间距
  static const double defaultLineHeight = 1.6;

  // 默认页边距
  static const double defaultPadding = 16.0;

  // 大文件阈值（字符数）
  static const int largeFileThreshold = 100000;

  // 默认文件排序字段
  static const String defaultSortField = 'modifiedTime';

  // 默认排序方向
  static const bool defaultSortAscending = false;
}
