import 'package:path/path.dart' as p;
import '../constants/app_constants.dart';
import '../../domain/entities/file_type.dart';

/// 文件工具类
class FileUtils {
  FileUtils._();

  /// 获取文件扩展名
  static String getExtension(String filePath) {
    return p.extension(filePath).toLowerCase();
  }

  /// 获取文件名（不含扩展名）
  static String getFileNameWithoutExtension(String filePath) {
    return p.basenameWithoutExtension(filePath);
  }

  /// 获取文件名（含扩展名）
  static String getFileName(String filePath) {
    return p.basename(filePath);
  }

  /// 获取文件目录
  static String getDirectory(String filePath) {
    return p.dirname(filePath);
  }

  /// 判断是否为支持的文件类型
  static bool isSupportedFile(String filePath) {
    final ext = getExtension(filePath);
    return AppConstants.supportedExtensions.contains(ext);
  }

  /// 根据扩展名获取文件类型
  static FileType getFileType(String filePath) {
    final ext = getExtension(filePath);
    switch (ext) {
      case AppConstants.mdExtension:
        return FileType.markdown;
      case AppConstants.texExtension:
        return FileType.latex;
      case AppConstants.htmlExtension:
      case AppConstants.htmExtension:
        return FileType.html;
      case AppConstants.xmlExtension:
        return FileType.xml;
      case AppConstants.jsonExtension:
        return FileType.json;
      case AppConstants.yamlExtension:
      case AppConstants.ymlExtension:
        return FileType.yaml;
      case AppConstants.csvExtension:
        return FileType.csv;
      case AppConstants.logExtension:
        return FileType.log;
      case AppConstants.iniExtension:
      case AppConstants.cfgExtension:
      case AppConstants.confExtension:
        return FileType.config;
      case AppConstants.txtExtension:
      default:
        return FileType.plainText;
    }
  }

  /// 根据文件类型获取扩展名
  static String getExtensionByType(FileType type) {
    switch (type) {
      case FileType.markdown:
        return AppConstants.mdExtension;
      case FileType.latex:
        return AppConstants.texExtension;
      case FileType.html:
        return AppConstants.htmlExtension;
      case FileType.xml:
        return AppConstants.xmlExtension;
      case FileType.json:
        return AppConstants.jsonExtension;
      case FileType.yaml:
        return AppConstants.yamlExtension;
      case FileType.csv:
        return AppConstants.csvExtension;
      case FileType.log:
        return AppConstants.logExtension;
      case FileType.config:
        return AppConstants.confExtension;
      case FileType.plainText:
        return AppConstants.txtExtension;
    }
  }

  /// 验证文件名是否合法
  static bool isValidFileName(String fileName) {
    if (fileName.isEmpty || fileName.length > 255) {
      return false;
    }
    // Windows 非法字符
    final invalidChars = RegExp(r'[<>:"/\\|?*\x00-\x1F]');
    if (invalidChars.hasMatch(fileName)) {
      return false;
    }
    // Windows 保留名
    final reservedNames = [
      'CON', 'PRN', 'AUX', 'NUL',
      'COM1', 'COM2', 'COM3', 'COM4', 'COM5', 'COM6', 'COM7', 'COM8', 'COM9',
      'LPT1', 'LPT2', 'LPT3', 'LPT4', 'LPT5', 'LPT6', 'LPT7', 'LPT8', 'LPT9',
    ];
    final nameWithoutExt = getFileNameWithoutExtension(fileName).toUpperCase();
    if (reservedNames.contains(nameWithoutExt)) {
      return false;
    }
    return true;
  }

  /// 格式化文件大小
  static String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }
}
