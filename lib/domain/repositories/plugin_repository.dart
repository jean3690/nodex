import '../entities/entities.dart';
import '../plugins/plugins.dart';

/// 插件仓库接口
abstract class PluginRepository {
  /// 获取所有已注册的插件
  List<Plugin> getAllPlugins();

  /// 根据 ID 获取插件
  Plugin? getPlugin(String id);

  /// 根据能力获取插件
  List<Plugin> getPluginsByCapability(String capability);

  /// 获取已启用的插件
  List<Plugin> getEnabledPlugins();

  /// 获取插件设置
  PluginSettings getPluginSettings(String pluginId);

  /// 保存插件设置
  Future<void> savePluginSettings(PluginSettings settings);

  /// 启用/禁用插件
  Future<void> setPluginEnabled(String pluginId, bool enabled);

  /// 获取插件清单列表
  List<PluginManifest> getPluginManifests();

  /// 初始化所有插件
  Future<void> initializePlugins(PluginContext context);

  /// 注册内置插件
  void registerBuiltInPlugins(List<Plugin> plugins);
}
