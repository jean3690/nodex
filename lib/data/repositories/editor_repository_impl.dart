import '../../domain/domain.dart';
import '../datasources/datasources.dart';

/// 编辑器仓库实现
class EditorRepositoryImpl implements EditorRepository {
  final CacheDataSource _cacheDataSource;

  EditorRepositoryImpl(this._cacheDataSource);

  @override
  Future<void> saveCache(EditorState state) async {
    await _cacheDataSource.saveEditorCache(state);
  }

  @override
  Future<EditorState?> loadCache() async {
    return _cacheDataSource.loadEditorCache();
  }

  @override
  Future<void> clearCache() async {
    await _cacheDataSource.clearEditorCache();
  }

  @override
  Future<void> saveUndoRedoStack(
    String filePath,
    List<EditAction> undoStack,
    List<EditAction> redoStack,
  ) async {
    await _cacheDataSource.saveUndoStack(filePath, undoStack);
    await _cacheDataSource.saveRedoStack(filePath, redoStack);
  }

  @override
  Future<(List<EditAction>, List<EditAction>)?> loadUndoRedoStack(String filePath) async {
    final undoStack = _cacheDataSource.loadUndoStack(filePath);
    final redoStack = _cacheDataSource.loadRedoStack(filePath);

    if (undoStack == null || redoStack == null) return null;
    return (undoStack, redoStack);
  }
}
