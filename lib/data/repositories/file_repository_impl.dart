import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import 'package:charset_converter/charset_converter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as p;
import '../../domain/domain.dart';
import '../datasources/datasources.dart';
import '../../core/core.dart';

/// 文件仓库实现
class FileRepositoryImpl implements FileRepository {
  final FileLocalDataSource _localDataSource;
  final SharedPreferences _prefs;
  final Uuid _uuid = const Uuid();

  static const String _favoritesKey = 'favorite_files';
  static const String _recentFilesKey = 'recent_files';
  static const int _maxRecentFiles = 20;

  Set<String> _favorites = {};
  List<String> _recentFiles = [];

  FileRepositoryImpl(this._localDataSource, this._prefs) {
    _loadFavorites();
    _loadRecentFiles();
  }

  void _loadFavorites() {
    final list = _prefs.getStringList(_favoritesKey) ?? [];
    _favorites = Set<String>.from(list);
  }

  Future<void> _saveFavorites() async {
    await _prefs.setStringList(_favoritesKey, _favorites.toList());
  }

  void _loadRecentFiles() {
    _recentFiles = _prefs.getStringList(_recentFilesKey) ?? [];
  }

  Future<void> _saveRecentFiles() async {
    await _prefs.setStringList(_recentFilesKey, _recentFiles);
  }

  void _addToRecentFiles(String path) {
    _recentFiles.remove(path);
    _recentFiles.insert(0, path);
    if (_recentFiles.length > _maxRecentFiles) {
      _recentFiles = _recentFiles.sublist(0, _maxRecentFiles);
    }
    _saveRecentFiles();
  }

  @override
  Future<List<FileItem>> getFileList(String directory) async {
    final dir = directory.isEmpty ? await getAppDirectory() : directory;
    final entities = await _localDataSource.getFiles(dir);
    final items = <FileItem>[];

    for (final entity in entities) {
      final stat = await _localDataSource.getStat(entity.path);
      final isDir = entity is Directory;

      items.add(FileItem(
        id: _uuid.v4(),
        path: entity.path,
        name: entity.path.split(Platform.pathSeparator).last,
        type: isDir ? FileType.plainText : FileUtils.getFileType(entity.path),
        modifiedTime: stat.modified,
        createdTime: stat.changed,
        isFolder: isDir,
        isFavorite: _favorites.contains(entity.path),
        size: isDir ? null : stat.size,
      ));
    }

    return items;
  }

  @override
  Future<FileItem> createFile(
      String directory, String name, FileType type) async {
    final dir = directory.isEmpty ? await getAppDirectory() : directory;
    final ext = FileUtils.getExtensionByType(type);
    final fileName = name.endsWith(ext) ? name : '$name$ext';
    final path = '$dir${Platform.pathSeparator}$fileName';

    await _localDataSource.createFile(path);
    final stat = await _localDataSource.getStat(path);

    return FileItem(
      id: _uuid.v4(),
      path: path,
      name: fileName,
      type: type,
      modifiedTime: stat.modified,
      createdTime: stat.changed,
      isFolder: false,
      size: 0,
    );
  }

  @override
  Future<FileItem> createFolder(String directory, String name) async {
    final dir = directory.isEmpty ? await getAppDirectory() : directory;
    final path = '$dir${Platform.pathSeparator}$name';
    await _localDataSource.createFolder(path);
    final stat = await _localDataSource.getStat(path);

    return FileItem(
      id: _uuid.v4(),
      path: path,
      name: name,
      type: FileType.plainText,
      modifiedTime: stat.modified,
      createdTime: stat.changed,
      isFolder: true,
    );
  }

  @override
  Future<void> deleteFile(String path) async {
    await _localDataSource.delete(path);
    _favorites.remove(path);
    _recentFiles.remove(path);
    await _saveFavorites();
    await _saveRecentFiles();
  }

  @override
  Future<FileItem> renameFile(String oldPath, String newName) async {
    final dir =
        oldPath.substring(0, oldPath.lastIndexOf(Platform.pathSeparator));
    final newPath = '$dir${Platform.pathSeparator}$newName';

    await _localDataSource.rename(oldPath, newPath);
    final stat = await _localDataSource.getStat(newPath);

    // 更新收藏状态
    if (_favorites.contains(oldPath)) {
      _favorites.remove(oldPath);
      _favorites.add(newPath);
      await _saveFavorites();
    }

    // 更新最近文件
    if (_recentFiles.contains(oldPath)) {
      _recentFiles.remove(oldPath);
      _recentFiles.insert(0, newPath);
      await _saveRecentFiles();
    }

    return FileItem(
      id: _uuid.v4(),
      path: newPath,
      name: newName,
      type: FileUtils.getFileType(newPath),
      modifiedTime: stat.modified,
      createdTime: stat.changed,
      isFolder: await _localDataSource.isDirectory(newPath),
      isFavorite: _favorites.contains(newPath),
      size: stat.size,
    );
  }

  @override
  Future<FileItem> moveFile(String oldPath, String newDirectory) async {
    final name = oldPath.split(Platform.pathSeparator).last;
    final newPath = '$newDirectory${Platform.pathSeparator}$name';

    await _localDataSource.move(oldPath, newPath);
    final stat = await _localDataSource.getStat(newPath);

    // 更新收藏状态
    if (_favorites.contains(oldPath)) {
      _favorites.remove(oldPath);
      _favorites.add(newPath);
      await _saveFavorites();
    }

    return FileItem(
      id: _uuid.v4(),
      path: newPath,
      name: name,
      type: FileUtils.getFileType(newPath),
      modifiedTime: stat.modified,
      createdTime: stat.changed,
      isFolder: false,
      isFavorite: _favorites.contains(newPath),
      size: stat.size,
    );
  }

  @override
  Future<FileItem> copyFile(String oldPath, String newDirectory) async {
    final name = oldPath.split(Platform.pathSeparator).last;
    final newPath = '$newDirectory${Platform.pathSeparator}$name';

    await _localDataSource.copyFile(oldPath, newPath);
    final stat = await _localDataSource.getStat(newPath);

    return FileItem(
      id: _uuid.v4(),
      path: newPath,
      name: name,
      type: FileUtils.getFileType(newPath),
      modifiedTime: stat.modified,
      createdTime: stat.changed,
      isFolder: false,
      size: stat.size,
    );
  }

  @override
  Future<FileItem> toggleFavorite(String path) async {
    if (_favorites.contains(path)) {
      _favorites.remove(path);
    } else {
      _favorites.add(path);
    }
    await _saveFavorites();

    final stat = await _localDataSource.getStat(path);
    return FileItem(
      id: _uuid.v4(),
      path: path,
      name: path.split(Platform.pathSeparator).last,
      type: FileUtils.getFileType(path),
      modifiedTime: stat.modified,
      createdTime: stat.changed,
      isFolder: await _localDataSource.isDirectory(path),
      isFavorite: _favorites.contains(path),
      size: stat.size,
    );
  }

  @override
  Future<String> readFile(String path, {String? encoding}) async {
    _addToRecentFiles(path);

    final bytes = await _localDataSource.readBytes(path);

    if (encoding != null && encoding != 'UTF-8' && encoding != 'UTF-8-BOM') {
      try {
        return await CharsetConverter.decode(encoding, bytes);
      } catch (e) {
        // 编码转换失败，尝试检测编码
        final detectedEncoding = EncodingUtils.detectEncoding(bytes);
        if (detectedEncoding != 'UTF-8') {
          try {
            return await CharsetConverter.decode(detectedEncoding, bytes);
          } catch (_) {
            // 最终回退到 UTF-8
          }
        }
      }
    }

    // 默认使用 UTF-8
    return utf8.decode(bytes);
  }

  @override
  Future<void> saveFile(String path, String content, {String? encoding}) async {
    List<int> bytes;

    if (encoding != null && encoding != 'UTF-8' && encoding != 'UTF-8-BOM') {
      try {
        bytes = await CharsetConverter.encode(encoding, content);
      } catch (e) {
        // 编码转换失败，使用 UTF-8
        bytes = utf8.encode(content);
      }
    } else {
      bytes = utf8.encode(content);
    }

    await _localDataSource.writeBytes(
      path,
      bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
    );
  }

  @override
  Future<FileItem?> getFileInfo(String path) async {
    if (!await _localDataSource.exists(path)) return null;

    final stat = await _localDataSource.getStat(path);
    return FileItem(
      id: _uuid.v4(),
      path: path,
      name: path.split(Platform.pathSeparator).last,
      type: FileUtils.getFileType(path),
      modifiedTime: stat.modified,
      createdTime: stat.changed,
      isFolder: await _localDataSource.isDirectory(path),
      isFavorite: _favorites.contains(path),
      size: stat.size,
    );
  }

  @override
  Future<bool> fileExists(String path) async {
    return _localDataSource.exists(path);
  }

  @override
  Future<String> getAppDirectory() async {
    final dir = await _localDataSource.getAppDirectory();
    return dir.path;
  }

  @override
  Future<FileItem?> importFile(String sourcePath) async {
    if (!await _localDataSource.exists(sourcePath)) return null;

    final appDir = await getAppDirectory();
    final name = p.basename(sourcePath);
    var newPath = p.join(appDir, name);

    // 处理文件名冲突
    if (await _localDataSource.exists(newPath)) {
      final baseName = p.basenameWithoutExtension(name);
      final ext = p.extension(name);
      var counter = 1;
      while (await _localDataSource.exists(newPath)) {
        newPath = p.join(appDir, '${baseName}_$counter$ext');
        counter++;
      }
    }

    await _localDataSource.copyFile(sourcePath, newPath);
    _addToRecentFiles(newPath);
    return await getFileInfo(newPath);
  }

  @override
  Future<void> exportFile(String sourcePath, String targetPath) async {
    // 确保目标目录存在
    final targetDir = p.dirname(targetPath);
    await Directory(targetDir).create(recursive: true);

    await _localDataSource.copyFile(sourcePath, targetPath);
  }

  @override
  Future<String> detectEncoding(String path) async {
    final bytes = await _localDataSource.readBytes(path);
    return EncodingUtils.detectEncoding(bytes);
  }

  @override
  Future<List<FileItem>> searchFiles(
    String directory,
    String query, {
    List<FileType>? types,
  }) async {
    final allFiles = await getFileList(directory);
    final queryLower = query.toLowerCase();

    return allFiles.where((file) {
      // 名称匹配
      final nameMatch = file.name.toLowerCase().contains(queryLower);

      // 类型过滤
      final typeMatch =
          types == null || types.isEmpty || types.contains(file.type);

      return nameMatch && typeMatch && !file.isFolder;
    }).toList();
  }

  /// 获取最近文件列表
  Future<List<FileItem>> getRecentFiles() async {
    final items = <FileItem>[];
    for (final path in _recentFiles) {
      final item = await getFileInfo(path);
      if (item != null) {
        items.add(item);
      }
    }
    return items;
  }

  /// 获取收藏文件列表
  Future<List<FileItem>> getFavoriteFiles() async {
    final items = <FileItem>[];
    for (final path in _favorites) {
      final item = await getFileInfo(path);
      if (item != null) {
        items.add(item);
      }
    }
    return items;
  }
}
