import '../../domain/domain.dart';
import '../datasources/datasources.dart';

/// 设置仓库实现
class SettingsRepositoryImpl implements SettingsRepository {
  final CacheDataSource _cacheDataSource;
  AppSettings _currentSettings = const AppSettings();

  SettingsRepositoryImpl(this._cacheDataSource);

  @override
  AppSettings get currentSettings => _currentSettings;

  @override
  Future<AppSettings> loadSettings() async {
    _currentSettings = _cacheDataSource.loadSettings() ?? const AppSettings();
    return _currentSettings;
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _cacheDataSource.saveSettings(settings);
    _currentSettings = settings;
  }

  @override
  Future<void> resetSettings() async {
    await saveSettings(const AppSettings());
  }
}
