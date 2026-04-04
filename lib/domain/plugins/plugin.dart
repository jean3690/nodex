import 'package:flutter/material.dart';
import 'plugin_context.dart';
import '../entities/file_type.dart';

/// 插件优先级
enum PluginPriority {
  low,
  normal,
  high,
}

/// 插件状态
enum PluginState {
  uninitialized,
  initialized,
  active,
  error,
  disposed,
}

/// 插件设置定义
class PluginSettingDefinition {
  final String key;
  final String label;
  final String description;
  final PluginSettingType type;
  final dynamic defaultValue;
  final List<dynamic>? options;
  final double? min;
  final double? max;

  const PluginSettingDefinition({
    required this.key,
    required this.label,
    required this.description,
    required this.type,
    required this.defaultValue,
    this.options,
    this.min,
    this.max,
  });
}

enum PluginSettingType {
  boolean,
  string,
  number,
  dropdown,
  color,
}

/// 基础插件接口
abstract class Plugin {
  /// 唯一标识符
  String get id;

  /// 显示名称
  String get name;

  /// 描述
  String get description;

  /// 版本
  String get version;

  /// 作者
  String get author;

  /// 图标
  IconData get icon;

  /// 优先级
  PluginPriority get priority => PluginPriority.normal;

  /// 支持的文件类型（空表示所有类型）
  Set<FileType> get supportedFileTypes => {};

  /// 标签
  Set<String> get tags => {};

  /// 设置定义
  Map<String, PluginSettingDefinition> get settingDefinitions => {};

  /// 初始化（应用启动时调用一次）
  Future<void> initialize(PluginContext context);

  /// 激活（启用时调用）
  Future<void> activate(PluginContext context);

  /// 停用（禁用时调用）
  Future<void> deactivate(PluginContext context);

  /// 销毁（应用关闭时调用）
  Future<void> dispose();

  /// 当前状态
  PluginState get state;

  /// 是否已启用
  bool get isEnabled;
}
