import '../entities/entities.dart';

/// 编辑器仓库接口
abstract class EditorRepository {
  /// 保存编辑状态缓存
  Future<void> saveCache(EditorState state);

  /// 加载编辑状态缓存
  Future<EditorState?> loadCache();

  /// 清除缓存
  Future<void> clearCache();

  /// 保存撤销/重做栈
  Future<void> saveUndoRedoStack(
    String filePath,
    List<EditAction> undoStack,
    List<EditAction> redoStack,
  );

  /// 加载撤销/重做栈
  Future<(List<EditAction>, List<EditAction>)?> loadUndoRedoStack(String filePath);
}
