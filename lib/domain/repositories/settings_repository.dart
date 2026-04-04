import '../entities/entities.dart';

/// 设置仓库接口
abstract class SettingsRepository {
  /// 当前设置（同步获取）
  AppSettings get currentSettings;

  /// 加载设置
  Future<AppSettings> loadSettings();

  /// 保存设置
  Future<void> saveSettings(AppSettings settings);

  /// 重置设置为默认
  Future<void> resetSettings();
}
