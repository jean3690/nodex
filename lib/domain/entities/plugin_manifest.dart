import 'package:equatable/equatable.dart';

/// 插件清单 - 包含插件元数据
class PluginManifest extends Equatable {
  final String id;
  final String name;
  final String description;
  final String version;
  final String author;
  final bool isBuiltIn;
  final Set<String> capabilities;
  final Set<String> supportedFileTypes;
  final Set<String> tags;
  final bool enabledByDefault;

  const PluginManifest({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    required this.author,
    this.isBuiltIn = true,
    required this.capabilities,
    this.supportedFileTypes = const {},
    this.tags = const {},
    this.enabledByDefault = true,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        version,
        author,
        isBuiltIn,
        capabilities,
        supportedFileTypes,
        tags,
        enabledByDefault,
      ];
}
