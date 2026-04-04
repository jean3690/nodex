import 'package:equatable/equatable.dart';
import '../plugins/plugin.dart';

/// 插件设置
class PluginSettings extends Equatable {
  final String pluginId;
  final bool isEnabled;
  final Map<String, dynamic> values;
  final DateTime lastModified;

  const PluginSettings({
    required this.pluginId,
    required this.isEnabled,
    required this.values,
    required this.lastModified,
  });

  /// 从定义创建默认设置
  factory PluginSettings.defaults(
    String pluginId,
    Map<String, PluginSettingDefinition> definitions,
  ) {
    final values = <String, dynamic>{};
    for (final entry in definitions.entries) {
      values[entry.key] = entry.value.defaultValue;
    }
    return PluginSettings(
      pluginId: pluginId,
      isEnabled: true,
      values: values,
      lastModified: DateTime.now(),
    );
  }

  PluginSettings copyWith({
    bool? isEnabled,
    Map<String, dynamic>? values,
  }) {
    return PluginSettings(
      pluginId: pluginId,
      isEnabled: isEnabled ?? this.isEnabled,
      values: values ?? this.values,
      lastModified: DateTime.now(),
    );
  }

  /// 获取设置值
  T getValue<T>(String key, T defaultValue) {
    final value = values[key];
    return value is T ? value : defaultValue;
  }

  @override
  List<Object?> get props => [pluginId, isEnabled, values, lastModified];
}
