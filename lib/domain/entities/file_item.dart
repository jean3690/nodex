import 'package:equatable/equatable.dart';
import 'file_type.dart';

/// 文件项实体
class FileItem extends Equatable {
  final String id;
  final String path;
  final String name;
  final FileType type;
  final DateTime modifiedTime;
  final DateTime createdTime;
  final bool isFolder;
  final bool isFavorite;
  final int? size;

  const FileItem({
    required this.id,
    required this.path,
    required this.name,
    required this.type,
    required this.modifiedTime,
    required this.createdTime,
    this.isFolder = false,
    this.isFavorite = false,
    this.size,
  });

  /// 复制并修改
  FileItem copyWith({
    String? id,
    String? path,
    String? name,
    FileType? type,
    DateTime? modifiedTime,
    DateTime? createdTime,
    bool? isFolder,
    bool? isFavorite,
    int? size,
  }) {
    return FileItem(
      id: id ?? this.id,
      path: path ?? this.path,
      name: name ?? this.name,
      type: type ?? this.type,
      modifiedTime: modifiedTime ?? this.modifiedTime,
      createdTime: createdTime ?? this.createdTime,
      isFolder: isFolder ?? this.isFolder,
      isFavorite: isFavorite ?? this.isFavorite,
      size: size ?? this.size,
    );
  }

  @override
  List<Object?> get props => [
        id,
        path,
        name,
        type,
        modifiedTime,
        createdTime,
        isFolder,
        isFavorite,
        size,
      ];
}

/// 文件排序字段
enum FileSortField {
  name,
  modifiedTime,
  createdTime,
  type,
  size,
}

/// 文件排序选项
class FileSortOption extends Equatable {
  final FileSortField field;
  final bool ascending;

  const FileSortOption({
    required this.field,
    this.ascending = false,
  });

  FileSortOption copyWith({
    FileSortField? field,
    bool? ascending,
  }) {
    return FileSortOption(
      field: field ?? this.field,
      ascending: ascending ?? this.ascending,
    );
  }

  @override
  List<Object?> get props => [field, ascending];
}
