import '../entities/entities.dart';

/// 文件仓库接口
abstract class FileRepository {
  /// 获取文件列表
  Future<List<FileItem>> getFileList(String directory);

  /// 创建文件
  Future<FileItem> createFile(String directory, String name, FileType type);

  /// 创建文件夹
  Future<FileItem> createFolder(String directory, String name);

  /// 删除文件/文件夹
  Future<void> deleteFile(String path);

  /// 重命名文件/文件夹
  Future<FileItem> renameFile(String oldPath, String newName);

  /// 移动文件/文件夹
  Future<FileItem> moveFile(String oldPath, String newDirectory);

  /// 复制文件
  Future<FileItem> copyFile(String oldPath, String newDirectory);

  /// 切换收藏状态
  Future<FileItem> toggleFavorite(String path);

  /// 读取文件内容
  Future<String> readFile(String path, {String? encoding});

  /// 保存文件内容
  Future<void> saveFile(String path, String content, {String? encoding});

  /// 获取文件信息
  Future<FileItem?> getFileInfo(String path);

  /// 检查文件是否存在
  Future<bool> fileExists(String path);

  /// 获取应用文档目录
  Future<String> getAppDirectory();

  /// 导入外部文件
  Future<FileItem?> importFile(String sourcePath);

  /// 导出文件
  Future<void> exportFile(String sourcePath, String targetPath);

  /// 检测文件编码
  Future<String> detectEncoding(String path);

  /// 搜索文件
  Future<List<FileItem>> searchFiles(
    String directory,
    String query, {
    List<FileType>? types,
  });
}
