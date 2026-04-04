import '../entities/file_type.dart';
import '../../presentation/widgets/touch_toolbar.dart';
import 'plugin.dart';
import 'plugin_context.dart';

/// 工具栏分区
enum ToolbarSection {
  undo,
  format,
  insert,
  standard,
  tools,
}

/// 工具栏插件接口
abstract class ToolbarPlugin implements Plugin {
  /// 提供工具栏操作
  List<ToolbarAction> getToolbarActions(PluginContext context);

  /// 是否为当前文件类型显示
  bool shouldShowFor(FileType fileType);

  /// 工具栏分区
  ToolbarSection get section => ToolbarSection.standard;
}
