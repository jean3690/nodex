import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/blocs.dart';
import '../../../domain/domain.dart';
import 'plugins_settings_page.dart';

/// 设置页面
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingsBloc(
        context.read<SettingsRepository>(),
      )..add(LoadSettings()),
      child: const SettingsView(),
    );
  }
}

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            children: [
              // 外观设置
              const _SectionHeader(title: '外观'),
              _ThemeModeTile(
                value: state.settings.themeMode,
                onChanged: (mode) {
                  context.read<SettingsBloc>().add(UpdateThemeMode(mode));
                },
              ),

              // 编辑器设置
              const _SectionHeader(title: '编辑器'),
              _FontSizeTile(
                value: state.settings.fontSize,
                onChanged: (size) {
                  context.read<SettingsBloc>().add(UpdateFontSize(size));
                },
              ),
              _LineHeightTile(
                value: state.settings.lineHeight,
                onChanged: (height) {
                  context.read<SettingsBloc>().add(UpdateLineHeight(height));
                },
              ),
              SwitchListTile(
                title: const Text('显示行号'),
                value: state.settings.showLineNumbers,
                onChanged: (value) {
                  context.read<SettingsBloc>().add(UpdateEditorSettings(
                    showLineNumbers: value,
                  ));
                },
              ),
              SwitchListTile(
                title: const Text('自动换行'),
                value: state.settings.wordWrap,
                onChanged: (value) {
                  context.read<SettingsBloc>().add(UpdateEditorSettings(
                    wordWrap: value,
                  ));
                },
              ),
              _TabSizeTile(
                value: state.settings.tabSize,
                onChanged: (size) {
                  context.read<SettingsBloc>().add(UpdateEditorSettings(
                    tabSize: size,
                  ));
                },
              ),

              // 自动保存
              const _SectionHeader(title: '自动保存'),
              SwitchListTile(
                title: const Text('启用自动保存'),
                value: state.settings.autoSaveEnabled,
                onChanged: (value) {
                  context.read<SettingsBloc>().add(UpdateAutoSave(
                    enabled: value,
                    interval: state.settings.autoSaveInterval,
                  ));
                },
              ),
              if (state.settings.autoSaveEnabled)
                _AutoSaveIntervalTile(
                  value: state.settings.autoSaveInterval,
                  onChanged: (interval) {
                    context.read<SettingsBloc>().add(UpdateAutoSave(
                      enabled: state.settings.autoSaveEnabled,
                      interval: interval,
                    ));
                  },
                ),

              // 移动端设置
              const _SectionHeader(title: '移动端'),
              _HandModeTile(
                value: state.settings.handMode,
                onChanged: (mode) {
                  context.read<SettingsBloc>().add(UpdateHandMode(mode));
                },
              ),
              _SplitRatioTile(
                value: state.settings.splitRatio,
                onChanged: (ratio) {
                  context.read<SettingsBloc>().add(UpdateSplitRatio(ratio));
                },
              ),

              // 插件
              const _SectionHeader(title: '插件'),
              ListTile(
                leading: const Icon(Icons.extension),
                title: const Text('插件管理'),
                subtitle: const Text('管理编辑器插件扩展'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PluginsSettingsPage(),
                    ),
                  );
                },
              ),

              // 重置
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: OutlinedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('重置设置'),
                        content: const Text('确定要恢复默认设置吗？'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('取消'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              context.read<SettingsBloc>().add(ResetSettings());
                            },
                            child: const Text('确定'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('恢复默认设置'),
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }
}

/// 分节标题
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}

/// 主题模式选择
class _ThemeModeTile extends StatelessWidget {
  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  const _ThemeModeTile({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('主题模式'),
      subtitle: Text(_getThemeModeLabel(value)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showThemeModePicker(context),
    );
  }

  void _showThemeModePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('跟随系统'),
              trailing: value == ThemeMode.system ? const Icon(Icons.check) : null,
              onTap: () {
                Navigator.pop(ctx);
                onChanged(ThemeMode.system);
              },
            ),
            ListTile(
              title: const Text('浅色模式'),
              trailing: value == ThemeMode.light ? const Icon(Icons.check) : null,
              onTap: () {
                Navigator.pop(ctx);
                onChanged(ThemeMode.light);
              },
            ),
            ListTile(
              title: const Text('深色模式'),
              trailing: value == ThemeMode.dark ? const Icon(Icons.check) : null,
              onTap: () {
                Navigator.pop(ctx);
                onChanged(ThemeMode.dark);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getThemeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return '跟随系统';
      case ThemeMode.light:
        return '浅色模式';
      case ThemeMode.dark:
        return '深色模式';
    }
  }
}

/// 字体大小
class _FontSizeTile extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _FontSizeTile({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('字体大小'),
      subtitle: Slider(
        value: value,
        min: 12,
        max: 24,
        divisions: 12,
        label: value.round().toString(),
        onChanged: onChanged,
      ),
      trailing: Text('${value.round()}'),
    );
  }
}

/// 行高
class _LineHeightTile extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _LineHeightTile({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('行间距'),
      subtitle: Slider(
        value: value,
        min: 1.0,
        max: 2.5,
        divisions: 15,
        label: value.toStringAsFixed(1),
        onChanged: onChanged,
      ),
      trailing: Text(value.toStringAsFixed(1)),
    );
  }
}

/// Tab 大小
class _TabSizeTile extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _TabSizeTile({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('Tab 缩进大小'),
      subtitle: Text('$value 空格'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: value > 2
                ? () => onChanged(value - 2)
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: value < 8
                ? () => onChanged(value + 2)
                : null,
          ),
        ],
      ),
    );
  }
}

/// 自动保存间隔
class _AutoSaveIntervalTile extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _AutoSaveIntervalTile({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('自动保存间隔'),
      subtitle: Text('$value 秒'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: value > 10
                ? () => onChanged(value - 10)
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: value < 120
                ? () => onChanged(value + 10)
                : null,
          ),
        ],
      ),
    );
  }
}

/// 左右手模式
class _HandModeTile extends StatelessWidget {
  final HandMode value;
  final ValueChanged<HandMode> onChanged;

  const _HandModeTile({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('单手操作模式'),
      subtitle: Text(value == HandMode.left ? '左手模式' : '右手模式'),
      trailing: SegmentedButton<HandMode>(
        selected: {value},
        onSelectionChanged: (modes) => onChanged(modes.first),
        segments: const [
          ButtonSegment(value: HandMode.left, label: Text('左手')),
          ButtonSegment(value: HandMode.right, label: Text('右手')),
        ],
      ),
    );
  }
}

/// 双栏分割比例
class _SplitRatioTile extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _SplitRatioTile({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('双栏编辑比例'),
      subtitle: Slider(
        value: value.toDouble(),
        min: 20,
        max: 80,
        divisions: 12,
        label: '$value%',
        onChanged: (v) => onChanged(v.round()),
      ),
      trailing: Text('$value%'),
    );
  }
}
