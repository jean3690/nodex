import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/domain.dart';

/// 文件管理状态
class FileManagerState extends Equatable {
  final String currentDirectory;
  final List<FileItem> files;
  final List<FileItem> filteredFiles;
  final FileSortOption sortOption;
  final String searchQuery;
  final List<FileType> filterTypes;
  final bool isLoading;
  final String? error;
  final Set<String> selectedIds;
  final bool isMultiSelectMode;

  const FileManagerState({
    this.currentDirectory = '',
    this.files = const [],
    this.filteredFiles = const [],
    this.sortOption = const FileSortOption(field: FileSortField.modifiedTime),
    this.searchQuery = '',
    this.filterTypes = const [],
    this.isLoading = false,
    this.error,
    this.selectedIds = const {},
    this.isMultiSelectMode = false,
  });

  factory FileManagerState.initial() => const FileManagerState();

  FileManagerState copyWith({
    String? currentDirectory,
    List<FileItem>? files,
    List<FileItem>? filteredFiles,
    FileSortOption? sortOption,
    String? searchQuery,
    List<FileType>? filterTypes,
    bool? isLoading,
    String? error,
    Set<String>? selectedIds,
    bool? isMultiSelectMode,
  }) {
    return FileManagerState(
      currentDirectory: currentDirectory ?? this.currentDirectory,
      files: files ?? this.files,
      filteredFiles: filteredFiles ?? this.filteredFiles,
      sortOption: sortOption ?? this.sortOption,
      searchQuery: searchQuery ?? this.searchQuery,
      filterTypes: filterTypes ?? this.filterTypes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedIds: selectedIds ?? this.selectedIds,
      isMultiSelectMode: isMultiSelectMode ?? this.isMultiSelectMode,
    );
  }

  /// 获取收藏的文件
  List<FileItem> get favoriteFiles =>
      files.where((f) => f.isFavorite).toList();

  /// 是否选中了所有文件
  bool get isAllSelected =>
      filteredFiles.isNotEmpty && selectedIds.length == filteredFiles.length;

  @override
  List<Object?> get props => [
        currentDirectory,
        files,
        filteredFiles,
        sortOption,
        searchQuery,
        filterTypes,
        isLoading,
        error,
        selectedIds,
        isMultiSelectMode,
      ];
}

/// 文件管理事件
abstract class FileManagerEvent extends Equatable {
  const FileManagerEvent();

  @override
  List<Object?> get props => [];
}

class LoadFiles extends FileManagerEvent {
  final String? directory;

  const LoadFiles([this.directory]);

  @override
  List<Object?> get props => [directory];
}

class CreateFile extends FileManagerEvent {
  final String name;
  final FileType type;

  const CreateFile(this.name, this.type);

  @override
  List<Object?> get props => [name, type];
}

class CreateFolder extends FileManagerEvent {
  final String name;

  const CreateFolder(this.name);

  @override
  List<Object?> get props => [name];
}

class DeleteFile extends FileManagerEvent {
  final String path;

  const DeleteFile(this.path);

  @override
  List<Object?> get props => [path];
}

class DeleteSelectedFiles extends FileManagerEvent {}

class RenameFile extends FileManagerEvent {
  final String oldPath;
  final String newName;

  const RenameFile(this.oldPath, this.newName);

  @override
  List<Object?> get props => [oldPath, newName];
}

class MoveFile extends FileManagerEvent {
  final String oldPath;
  final String newDirectory;

  const MoveFile(this.oldPath, this.newDirectory);

  @override
  List<Object?> get props => [oldPath, newDirectory];
}

class CopyFile extends FileManagerEvent {
  final String oldPath;
  final String newDirectory;

  const CopyFile(this.oldPath, this.newDirectory);

  @override
  List<Object?> get props => [oldPath, newDirectory];
}

class ToggleFavorite extends FileManagerEvent {
  final String path;

  const ToggleFavorite(this.path);

  @override
  List<Object?> get props => [path];
}

class SetSortOption extends FileManagerEvent {
  final FileSortOption sortOption;

  const SetSortOption(this.sortOption);

  @override
  List<Object?> get props => [sortOption];
}

class SearchFiles extends FileManagerEvent {
  final String query;

  const SearchFiles(this.query);

  @override
  List<Object?> get props => [query];
}

class SetFilterTypes extends FileManagerEvent {
  final List<FileType> types;

  const SetFilterTypes(this.types);

  @override
  List<Object?> get props => [types];
}

class ToggleMultiSelect extends FileManagerEvent {
  final String? fileId;

  const ToggleMultiSelect({this.fileId});

  @override
  List<Object?> get props => [fileId];
}

class SelectAllFiles extends FileManagerEvent {}

class ClearSelection extends FileManagerEvent {}

class NavigateUp extends FileManagerEvent {}

class NavigateToDirectory extends FileManagerEvent {
  final String directory;

  const NavigateToDirectory(this.directory);

  @override
  List<Object?> get props => [directory];
}

class ImportFiles extends FileManagerEvent {
  final List<String> sourcePaths;

  const ImportFiles(this.sourcePaths);

  @override
  List<Object?> get props => [sourcePaths];
}

class ExportFile extends FileManagerEvent {
  final String sourcePath;
  final String targetPath;

  const ExportFile(this.sourcePath, this.targetPath);

  @override
  List<Object?> get props => [sourcePath, targetPath];
}

/// 文件管理 BLoC
class FileManagerBloc extends Bloc<FileManagerEvent, FileManagerState> {
  final FileRepository _repository;

  FileManagerBloc(this._repository) : super(FileManagerState.initial()) {
    on<LoadFiles>(_onLoadFiles);
    on<CreateFile>(_onCreateFile);
    on<CreateFolder>(_onCreateFolder);
    on<DeleteFile>(_onDeleteFile);
    on<DeleteSelectedFiles>(_onDeleteSelectedFiles);
    on<RenameFile>(_onRenameFile);
    on<MoveFile>(_onMoveFile);
    on<CopyFile>(_onCopyFile);
    on<ToggleFavorite>(_onToggleFavorite);
    on<SetSortOption>(_onSetSortOption);
    on<SearchFiles>(_onSearchFiles);
    on<SetFilterTypes>(_onSetFilterTypes);
    on<ToggleMultiSelect>(_onToggleMultiSelect);
    on<SelectAllFiles>(_onSelectAllFiles);
    on<ClearSelection>(_onClearSelection);
    on<NavigateUp>(_onNavigateUp);
    on<NavigateToDirectory>(_onNavigateToDirectory);
    on<ImportFiles>(_onImportFiles);
    on<ExportFile>(_onExportFile);
  }

  Future<void> _onLoadFiles(
    LoadFiles event,
    Emitter<FileManagerState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final directory = event.directory?.isEmpty ?? true
          ? await _repository.getAppDirectory()
          : event.directory!;
      final files = await _repository.getFileList(directory);
      final sortedFiles = _sortFiles(files, state.sortOption);

      emit(state.copyWith(
        currentDirectory: directory,
        files: sortedFiles,
        filteredFiles: _filterFiles(sortedFiles, state.searchQuery, state.filterTypes),
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> _onCreateFile(
    CreateFile event,
    Emitter<FileManagerState> emit,
  ) async {
    try {
      await _repository.createFile(
        state.currentDirectory,
        event.name,
        event.type,
      );
      add(LoadFiles(state.currentDirectory));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onCreateFolder(
    CreateFolder event,
    Emitter<FileManagerState> emit,
  ) async {
    try {
      await _repository.createFolder(state.currentDirectory, event.name);
      add(LoadFiles(state.currentDirectory));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onDeleteFile(
    DeleteFile event,
    Emitter<FileManagerState> emit,
  ) async {
    try {
      await _repository.deleteFile(event.path);
      add(LoadFiles(state.currentDirectory));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onDeleteSelectedFiles(
    DeleteSelectedFiles event,
    Emitter<FileManagerState> emit,
  ) async {
    try {
      for (final id in state.selectedIds) {
        final file = state.files.firstWhere((f) => f.id == id);
        await _repository.deleteFile(file.path);
      }
      emit(state.copyWith(selectedIds: {}, isMultiSelectMode: false));
      add(LoadFiles(state.currentDirectory));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onRenameFile(
    RenameFile event,
    Emitter<FileManagerState> emit,
  ) async {
    try {
      await _repository.renameFile(event.oldPath, event.newName);
      add(LoadFiles(state.currentDirectory));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onMoveFile(
    MoveFile event,
    Emitter<FileManagerState> emit,
  ) async {
    try {
      await _repository.moveFile(event.oldPath, event.newDirectory);
      add(LoadFiles(state.currentDirectory));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onCopyFile(
    CopyFile event,
    Emitter<FileManagerState> emit,
  ) async {
    try {
      await _repository.copyFile(event.oldPath, event.newDirectory);
      add(LoadFiles(state.currentDirectory));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<FileManagerState> emit,
  ) async {
    try {
      await _repository.toggleFavorite(event.path);
      add(LoadFiles(state.currentDirectory));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  void _onSetSortOption(
    SetSortOption event,
    Emitter<FileManagerState> emit,
  ) {
    final sortedFiles = _sortFiles(state.files, event.sortOption);
    emit(state.copyWith(
      sortOption: event.sortOption,
      files: sortedFiles,
      filteredFiles: _filterFiles(sortedFiles, state.searchQuery, state.filterTypes),
    ));
  }

  void _onSearchFiles(
    SearchFiles event,
    Emitter<FileManagerState> emit,
  ) {
    emit(state.copyWith(
      searchQuery: event.query,
      filteredFiles: _filterFiles(state.files, event.query, state.filterTypes),
    ));
  }

  void _onSetFilterTypes(
    SetFilterTypes event,
    Emitter<FileManagerState> emit,
  ) {
    emit(state.copyWith(
      filterTypes: event.types,
      filteredFiles: _filterFiles(state.files, state.searchQuery, event.types),
    ));
  }

  void _onToggleMultiSelect(
    ToggleMultiSelect event,
    Emitter<FileManagerState> emit,
  ) {
    if (event.fileId == null) {
      // 切换多选模式
      emit(state.copyWith(
        isMultiSelectMode: !state.isMultiSelectMode,
        selectedIds: !state.isMultiSelectMode ? const {} : state.selectedIds,
      ));
    } else {
      // 切换单个文件选中状态
      final newSelectedIds = Set<String>.from(state.selectedIds);
      if (newSelectedIds.contains(event.fileId)) {
        newSelectedIds.remove(event.fileId);
      } else {
        newSelectedIds.add(event.fileId!);
      }
      emit(state.copyWith(selectedIds: newSelectedIds));
    }
  }

  void _onSelectAllFiles(
    SelectAllFiles event,
    Emitter<FileManagerState> emit,
  ) {
    emit(state.copyWith(
      selectedIds: state.filteredFiles.map((f) => f.id).toSet(),
    ));
  }

  void _onClearSelection(
    ClearSelection event,
    Emitter<FileManagerState> emit,
  ) {
    emit(state.copyWith(
      selectedIds: const {},
      isMultiSelectMode: false,
    ));
  }

  void _onNavigateUp(
    NavigateUp event,
    Emitter<FileManagerState> emit,
  ) {
    if (state.currentDirectory.isNotEmpty) {
      final parts = state.currentDirectory.split('/');
      if (parts.length > 1) {
        parts.removeLast();
        add(LoadFiles(parts.join('/')));
      }
    }
  }

  void _onNavigateToDirectory(
    NavigateToDirectory event,
    Emitter<FileManagerState> emit,
  ) {
    add(LoadFiles(event.directory));
  }

  List<FileItem> _sortFiles(List<FileItem> files, FileSortOption option) {
    final sortedFiles = List<FileItem>.from(files);

    // 收藏文件优先
    sortedFiles.sort((a, b) {
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }

      // 文件夹优先
      if (a.isFolder != b.isFolder) {
        return a.isFolder ? -1 : 1;
      }

      int result;
      switch (option.field) {
        case FileSortField.name:
          result = a.name.compareTo(b.name);
          break;
        case FileSortField.modifiedTime:
          result = a.modifiedTime.compareTo(b.modifiedTime);
          break;
        case FileSortField.createdTime:
          result = a.createdTime.compareTo(b.createdTime);
          break;
        case FileSortField.type:
          result = a.type.index.compareTo(b.type.index);
          break;
        case FileSortField.size:
          result = (a.size ?? 0).compareTo(b.size ?? 0);
          break;
      }

      return option.ascending ? result : -result;
    });

    return sortedFiles;
  }

  List<FileItem> _filterFiles(
    List<FileItem> files,
    String query,
    List<FileType> types,
  ) {
    return files.where((file) {
      // 搜索过滤
      if (query.isNotEmpty &&
          !file.name.toLowerCase().contains(query.toLowerCase())) {
        return false;
      }

      // 类型过滤
      if (types.isNotEmpty && !file.isFolder && !types.contains(file.type)) {
        return false;
      }

      return true;
    }).toList();
  }

  Future<void> _onImportFiles(
    ImportFiles event,
    Emitter<FileManagerState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      for (final sourcePath in event.sourcePaths) {
        await _repository.importFile(sourcePath);
      }
      add(LoadFiles(state.currentDirectory));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: '导入失败: ${e.toString()}'));
    }
  }

  Future<void> _onExportFile(
    ExportFile event,
    Emitter<FileManagerState> emit,
  ) async {
    try {
      await _repository.exportFile(event.sourcePath, event.targetPath);
    } catch (e) {
      emit(state.copyWith(error: '导出失败: ${e.toString()}'));
    }
  }
}
