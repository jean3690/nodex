import 'dart:typed_data';
import '../constants/app_constants.dart';

/// 编码转换异常
class EncodingException implements Exception {
  final String message;
  final String? encoding;

  const EncodingException(this.message, {this.encoding});

  @override
  String toString() => 'EncodingException: $message${encoding != null ? ' (encoding: $encoding)' : ''}';
}

/// 编码工具类
class EncodingUtils {
  EncodingUtils._();

  /// 检测 BOM 并返回编码类型
  static String? detectBOM(Uint8List bytes) {
    if (bytes.length < 2) return null;

    // UTF-8 BOM: EF BB BF
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      return AppConstants.utf8Bom;
    }

    // UTF-16 LE BOM: FF FE
    if (bytes[0] == 0xFF && bytes[1] == 0xFE) {
      return 'UTF-16LE';
    }

    // UTF-16 BE BOM: FE FF
    if (bytes[0] == 0xFE && bytes[1] == 0xFF) {
      return 'UTF-16BE';
    }

    // UTF-32 LE BOM: FF FE 00 00
    if (bytes.length >= 4 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xFE &&
        bytes[2] == 0x00 &&
        bytes[3] == 0x00) {
      return 'UTF-32LE';
    }

    // UTF-32 BE BOM: 00 00 FE FF
    if (bytes.length >= 4 &&
        bytes[0] == 0x00 &&
        bytes[1] == 0x00 &&
        bytes[2] == 0xFE &&
        bytes[3] == 0xFF) {
      return 'UTF-32BE';
    }

    return null;
  }

  /// 简单编码检测（基于字节特征）
  /// 返回检测到的编码名称和置信度
  static EncodingDetectionResult detectEncodingWithConfidence(Uint8List bytes) {
    // 先检查 BOM
    final bomEncoding = detectBOM(bytes);
    if (bomEncoding != null) {
      return EncodingDetectionResult(
        encoding: bomEncoding,
        confidence: 1.0,
        hasBOM: true,
      );
    }

    // 检查是否为纯 ASCII 或 UTF-8
    bool isAscii = true;
    bool isUtf8 = true;
    int utf8MultiByteCount = 0;
    int gbkScore = 0;

    for (int i = 0; i < bytes.length; i++) {
      final byte = bytes[i];

      // ASCII 检查
      if (byte > 127) {
        isAscii = false;
      }

      // UTF-8 验证
      if (isUtf8 && byte >= 0x80) {
        int followBytes = 0;
        if ((byte & 0xE0) == 0xC0) {
          followBytes = 1;
        } else if ((byte & 0xF0) == 0xE0) {
          followBytes = 2;
        } else if ((byte & 0xF8) == 0xF0) {
          followBytes = 3;
        } else {
          isUtf8 = false;
        }

        if (isUtf8 && followBytes > 0) {
          bool valid = true;
          for (int j = 1; j <= followBytes; j++) {
            if (i + j >= bytes.length || (bytes[i + j] & 0xC0) != 0x80) {
              valid = false;
              isUtf8 = false;
              break;
            }
          }
          if (valid) {
            utf8MultiByteCount++;
            i += followBytes;
          }
        }
      }

      // GBK 特征检测
      if (byte >= 0x81 && byte <= 0xFE && i + 1 < bytes.length) {
        final next = bytes[i + 1];
        if ((next >= 0x40 && next <= 0xFE) && next != 0x7F) {
          gbkScore++;
          i++;
        }
      }
    }

    // 计算置信度
    if (isAscii) {
      return EncodingDetectionResult(
        encoding: AppConstants.utf8,
        confidence: 1.0,
        hasBOM: false,
      );
    }

    if (isUtf8 && utf8MultiByteCount > 0) {
      return EncodingDetectionResult(
        encoding: AppConstants.utf8,
        confidence: 0.9,
        hasBOM: false,
      );
    }

    if (gbkScore > 5) {
      final confidence = (gbkScore / 100).clamp(0.5, 0.85);
      return EncodingDetectionResult(
        encoding: AppConstants.gbk,
        confidence: confidence,
        hasBOM: false,
      );
    }

    // 默认返回 UTF-8，低置信度
    return EncodingDetectionResult(
      encoding: AppConstants.utf8,
      confidence: 0.5,
      hasBOM: false,
    );
  }

  /// 简单编码检测（兼容旧接口）
  static String detectEncoding(Uint8List bytes) {
    return detectEncodingWithConfidence(bytes).encoding;
  }

  /// 获取编码显示名称
  static String getEncodingDisplayName(String encoding) {
    switch (encoding) {
      case AppConstants.utf8:
        return 'UTF-8';
      case AppConstants.utf8Bom:
        return 'UTF-8 (BOM)';
      case AppConstants.gbk:
        return 'GBK (简体中文)';
      case AppConstants.gb2312:
        return 'GB2312 (简体中文)';
      case AppConstants.big5:
        return 'BIG5 (繁体中文)';
      case AppConstants.shiftJis:
        return 'SHIFT-JIS (日文)';
      case AppConstants.eucKr:
        return 'EUC-KR (韩文)';
      case AppConstants.iso88591:
        return 'ISO-8859-1 (西欧)';
      case AppConstants.windows1252:
        return 'Windows-1252 (西欧)';
      case AppConstants.utf16le:
        return 'UTF-16 LE';
      case AppConstants.utf16be:
        return 'UTF-16 BE';
      default:
        return encoding;
    }
  }

  /// 检查编码是否受支持
  static bool isEncodingSupported(String encoding) {
    return AppConstants.supportedEncodings.contains(encoding);
  }

  /// 获取所有支持的编码列表（分组）
  static Map<String, List<String>> getGroupedEncodings() {
    return {
      'Unicode': [
        AppConstants.utf8,
        AppConstants.utf8Bom,
        AppConstants.utf16le,
        AppConstants.utf16be,
      ],
      '中文': [
        AppConstants.gbk,
        AppConstants.gb2312,
        AppConstants.big5,
      ],
      '日韩': [
        AppConstants.shiftJis,
        AppConstants.eucKr,
      ],
      '西欧': [
        AppConstants.iso88591,
        AppConstants.windows1252,
      ],
    };
  }

  /// 获取编码的文件扩展名建议
  static String? getSuggestedExtension(String encoding) {
    // 大多数编码不需要特殊扩展名
    return null;
  }
}

/// 编码检测结果
class EncodingDetectionResult {
  final String encoding;
  final double confidence;
  final bool hasBOM;

  const EncodingDetectionResult({
    required this.encoding,
    required this.confidence,
    required this.hasBOM,
  });

  /// 是否为高置信度检测结果
  bool get isHighConfidence => confidence >= 0.8;

  @override
  String toString() => 'EncodingDetectionResult(encoding: $encoding, confidence: $confidence, hasBOM: $hasBOM)';
}
