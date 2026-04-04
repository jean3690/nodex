import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../domain/entities/plugin_settings.dart';

/// 插件本地数据源
class PluginLocalDataSource {
  static const String _settingsKey = 'plugin_settings';
  final SharedPreferences _prefs;

  PluginLocalDataSource(this._prefs);

  /// 加载所有插件设置
  Map<String, PluginSettings> loadAllSettings() {
    final json = _prefs.getString(_settingsKey);
    if (json == null) return {};

    try {
      final Map<String, dynamic> decoded = jsonDecode(json);
      return decoded.map((key, value) => MapEntry(
            key,
            PluginSettings(
              pluginId: value['pluginId'] as String,
              isEnabled: value['isEnabled'] as bool,
              values: Map<String, dynamic>.from(value['values'] as Map),
              lastModified: DateTime.parse(value['lastModified'] as String),
            ),
          ));
    } catch (e) {
      return {};
    }
  }

  /// 保存插件设置
  Future<void> saveSettings(PluginSettings settings) async {
    final allSettings = loadAllSettings();
    allSettings[settings.pluginId] = settings;

    final encoded = jsonEncode(allSettings.map((key, value) => MapEntry(
          key,
          {
            'pluginId': value.pluginId,
            'isEnabled': value.isEnabled,
            'values': value.values,
            'lastModified': value.lastModified.toIso8601String(),
          },
        )));

    await _prefs.setString(_settingsKey, encoded);
  }

  /// 保存所有设置
  Future<void> saveAllSettings(Map<String, PluginSettings> settings) async {
    final encoded = jsonEncode(settings.map((key, value) => MapEntry(
          key,
          {
            'pluginId': value.pluginId,
            'isEnabled': value.isEnabled,
            'values': value.values,
            'lastModified': value.lastModified.toIso8601String(),
          },
        )));

    await _prefs.setString(_settingsKey, encoded);
  }
}
