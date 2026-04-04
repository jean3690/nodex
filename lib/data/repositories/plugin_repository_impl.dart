import 'package:flutter/foundation.dart';
import '../../domain/domain.dart';
import '../datasources/datasources.dart';

/// 插件仓库实现
class PluginRepositoryImpl implements PluginRepository {
  final PluginLocalDataSource _localDataSource;
  final List<Plugin> _registeredPlugins = [];
  final Map<String, PluginSettings> _settingsCache = {};
  PluginContext? _context;

  PluginRepositoryImpl(this._localDataSource);

  @override
  void registerBuiltInPlugins(List<Plugin> plugins) {
    _registeredPlugins.clear();
    _registeredPlugins.addAll(plugins);
    // 按优先级排序
    _registeredPlugins.sort(
        (a, b) => b.priority.index.compareTo(a.priority.index));
  }

  @override
  List<Plugin> getAllPlugins() => List.unmodifiable(_registeredPlugins);

  @override
  Plugin? getPlugin(String id) {
    try {
      return _registeredPlugins.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Plugin> getPluginsByCapability(String capability) {
    return _registeredPlugins.where((p) {
      if (capability == 'toolbar') return p is ToolbarPlugin;
      if (capability == 'syntax') return p is SyntaxPlugin;
      if (capability == 'theme') return p is ThemePlugin;
      return false;
    }).toList();
  }

  @override
  List<Plugin> getEnabledPlugins() {
    return _registeredPlugins.where((p) {
      final settings = getPluginSettings(p.id);
      return settings.isEnabled;
    }).toList();
  }

  @override
  PluginSettings getPluginSettings(String pluginId) {
    if (_settingsCache.containsKey(pluginId)) {
      return _settingsCache[pluginId]!;
    }

    final plugin = getPlugin(pluginId);
    if (plugin == null) {
      throw Exception('Plugin not found: $pluginId');
    }

    final storedSettings = _localDataSource.loadAllSettings();
    final settings = storedSettings[pluginId] ??
        PluginSettings.defaults(pluginId, plugin.settingDefinitions);

    _settingsCache[pluginId] = settings;
    return settings;
  }

  @override
  Future<void> savePluginSettings(PluginSettings settings) async {
    await _localDataSource.saveSettings(settings);
    _settingsCache[settings.pluginId] = settings;

    // 应用启用/禁用变更
    final plugin = getPlugin(settings.pluginId);
    if (plugin != null && _context != null) {
      if (settings.isEnabled && plugin.state == PluginState.initialized) {
        await plugin.activate(_context!);
      } else if (!settings.isEnabled && plugin.state == PluginState.active) {
        await plugin.deactivate(_context!);
      }
    }
  }

  @override
  Future<void> setPluginEnabled(String pluginId, bool enabled) async {
    final settings = getPluginSettings(pluginId);
    await savePluginSettings(settings.copyWith(isEnabled: enabled));
  }

  @override
  List<PluginManifest> getPluginManifests() {
    return _registeredPlugins
        .map((p) => PluginManifest(
              id: p.id,
              name: p.name,
              description: p.description,
              version: p.version,
              author: p.author,
              capabilities: _getCapabilities(p),
              supportedFileTypes: p.supportedFileTypes.map((t) => t.name).toSet(),
              tags: p.tags,
            ))
        .toList();
  }

  Set<String> _getCapabilities(Plugin plugin) {
    final capabilities = <String>{};
    if (plugin is ToolbarPlugin) capabilities.add('toolbar');
    if (plugin is SyntaxPlugin) capabilities.add('syntax');
    if (plugin is ThemePlugin) capabilities.add('theme');
    return capabilities;
  }

  @override
  Future<void> initializePlugins(PluginContext context) async {
    _context = context;
    final storedSettings = _localDataSource.loadAllSettings();

    for (final plugin in _registeredPlugins) {
      try {
        await plugin.initialize(context);

        final settings = storedSettings[plugin.id] ??
            PluginSettings.defaults(plugin.id, plugin.settingDefinitions);
        _settingsCache[plugin.id] = settings;

        if (settings.isEnabled) {
          await plugin.activate(context);
        }
      } catch (e) {
        debugPrint('Failed to initialize plugin ${plugin.id}: $e');
      }
    }
  }
}
