import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

/// 文件操作异常
class FileOperationException implements Exception {
  final String message;
  final String? path;
  final Object? cause;

  const FileOperationException(
    this.message, {
    this.path,
    this.cause,
  });

  @override
  String toString() => 'FileOperationException: $message${path != null ? ' (path: $path)' : ''}';
}

/// 本地文件数据源
class FileLocalDataSource {
  /// 大文件阈值 (10MB)
  static const int largeFileThreshold = 10 * 1024 * 1024;

  /// 分块大小 (1MB)
  static const int chunkSize = 1024 * 1024;

  /// 获取应用文档目录
  Future<Directory> getAppDirectory() async {
    try {
      if (Platform.isAndroid) {
        return await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
      }
      return await getApplicationDocumentsDirectory();
    } catch (e) {
      throw FileOperationException(
        '无法获取应用目录',
        cause: e,
      );
    }
  }

  /// 获取文件列表
  Future<List<FileSystemEntity>> getFiles(String directory) async {
    try {
      final dir = Directory(directory);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
        return [];
      }
      return dir.list().toList();
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法读取目录: ${e.message}',
        path: directory,
        cause: e,
      );
    }
  }

  /// 创建文件
  Future<File> createFile(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) {
        await file.create(recursive: true);
      }
      return file;
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法创建文件: ${e.message}',
        path: path,
        cause: e,
      );
    }
  }

  /// 创建文件夹
  Future<Directory> createFolder(String path) async {
    try {
      final dir = Directory(path);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir;
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法创建文件夹: ${e.message}',
        path: path,
        cause: e,
      );
    }
  }

  /// 删除文件/文件夹
  Future<void> delete(String path) async {
    try {
      final isDir = await isDirectory(path);
      final entity = isDir ? Directory(path) : File(path);
      if (await entity.exists()) {
        await entity.delete(recursive: true);
      }
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法删除: ${e.message}',
        path: path,
        cause: e,
      );
    }
  }

  /// 重命名
  Future<FileSystemEntity> rename(String oldPath, String newPath) async {
    try {
      final isDir = await isDirectory(oldPath);
      if (isDir) {
        return await Directory(oldPath).rename(newPath);
      }
      return await File(oldPath).rename(newPath);
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法重命名: ${e.message}',
        path: oldPath,
        cause: e,
      );
    }
  }

  /// 移动
  Future<FileSystemEntity> move(String oldPath, String newPath) async {
    try {
      final newPathDir = p.dirname(newPath);
      await Directory(newPathDir).create(recursive: true);
      return await rename(oldPath, newPath);
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法移动文件: ${e.message}',
        path: oldPath,
        cause: e,
      );
    }
  }

  /// 复制文件
  Future<File> copyFile(String oldPath, String newPath) async {
    try {
      final newPathDir = p.dirname(newPath);
      await Directory(newPathDir).create(recursive: true);
      return await File(oldPath).copy(newPath);
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法复制文件: ${e.message}',
        path: oldPath,
        cause: e,
      );
    }
  }

  /// 读取文件内容
  Future<Uint8List> readBytes(String path) async {
    try {
      final file = File(path);
      final length = await file.length();

      // 大文件警告
      if (length > largeFileThreshold) {
        // 返回空数组，由调用方决定是否分块读取
        // 这里简化处理，实际应用应该实现分块加载
      }

      return await file.readAsBytes();
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法读取文件: ${e.message}',
        path: path,
        cause: e,
      );
    }
  }

  /// 分块读取文件
  Stream<Uint8List> readBytesStream(String path, {int? start, int? end}) async* {
    try {
      final file = File(path);
      final raf = await file.open();

      if (start != null) {
        await raf.setPosition(start);
      }

      final totalBytes = end != null ? end - (start ?? 0) : null;
      int bytesRead = 0;

      while (totalBytes == null || bytesRead < totalBytes) {
        final bytesToRead = totalBytes != null
            ? [chunkSize, totalBytes - bytesRead].reduce((a, b) => a < b ? a : b)
            : chunkSize;

        final bytes = await raf.read(bytesToRead);
        if (bytes.isEmpty) break;

        yield bytes;
        bytesRead += bytes.length;
      }

      await raf.close();
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法读取文件流: ${e.message}',
        path: path,
        cause: e,
      );
    }
  }

  /// 写入文件内容
  Future<void> writeBytes(String path, Uint8List bytes, {bool append = false}) async {
    try {
      final file = File(path);
      if (append) {
        await file.writeAsBytes(bytes, mode: FileMode.append);
      } else {
        await file.writeAsBytes(bytes);
      }
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法写入文件: ${e.message}',
        path: path,
        cause: e,
      );
    }
  }

  /// 检查文件是否存在
  Future<bool> exists(String path) async {
    try {
      final type = await FileSystemEntity.type(path);
      return type != FileSystemEntityType.notFound;
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法检查文件是否存在: ${e.message}',
        path: path,
        cause: e,
      );
    }
  }

  /// 检查是否为目录
  Future<bool> isDirectory(String path) async {
    try {
      final type = await FileSystemEntity.type(path);
      return type == FileSystemEntityType.directory;
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法检查文件类型: ${e.message}',
        path: path,
        cause: e,
      );
    }
  }

  /// 获取文件信息
  Future<FileStat> getStat(String path) async {
    try {
      return await FileStat.stat(path);
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法获取文件信息: ${e.message}',
        path: path,
        cause: e,
      );
    }
  }

  /// 获取文件大小
  Future<int> getFileSize(String path) async {
    try {
      return await File(path).length();
    } on FileSystemException catch (e) {
      throw FileOperationException(
        '无法获取文件大小: ${e.message}',
        path: path,
        cause: e,
      );
    }
  }
}
