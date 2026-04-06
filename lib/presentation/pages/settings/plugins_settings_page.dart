import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/plugin/plugin_bloc.dart';
import '../../../domain/domain.dart';

/// 插件设置页面
class PluginsSettingsPage extends StatelessWidget {
  const PluginsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PluginBloc(
        context.read<PluginRepository>(),
      )..add(LoadPlugins()),
      child: const PluginsSettingsView(),
    );
  }
}

class PluginsSettingsView extends StatelessWidget {
  const PluginsSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('插件管理'),
      ),
      body: BlocBuilder<PluginBloc, PluginBlocState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null) {
            return Center(child: Text('错误: ${state.error}'));
          }

          if (state.plugins.isEmpty) {
            return const Center(child: Text('暂无插件'));
          }

          // 按能力分组
          final toolbarPlugins = state.plugins
              .where((p) => p.capabilities.contains('toolbar'))
              .toList();
          final syntaxPlugins = state.plugins
              .where((p) => p.capabilities.contains('syntax'))
              .toList();
          final themePlugins = state.plugins
              .where((p) => p.capabilities.contains('theme'))
              .toList();

          return ListView(
            children: [
              if (toolbarPlugins.isNotEmpty) ...[
                const _SectionHeader(title: '工具栏插件'),
                ...toolbarPlugins.map((p) => _PluginTile(
                      manifest: p,
                      settings: state.settings[p.id]!,
                    )),
              ],
              if (syntaxPlugins.isNotEmpty) ...[
                const _SectionHeader(title: '语法高亮插件'),
                ...syntaxPlugins.map((p) => _PluginTile(
                      manifest: p,
                      settings: state.settings[p.id]!,
                    )),
              ],
              if (themePlugins.isNotEmpty) ...[
                const _SectionHeader(title: '主题插件'),
                ...themePlugins.map((p) => _PluginTile(
                      manifest: p,
                      settings: state.settings[p.id]!,
                    )),
              ],
            ],
          );
        },
      ),
    );
  }
}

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

class _PluginTile extends StatelessWidget {
  final PluginManifest manifest;
  final PluginSettings settings;

  const _PluginTile({
    required this.manifest,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(_getIconForCapability(manifest.capabilities.first)),
      title: Text(manifest.name),
      subtitle: Text(
        manifest.description,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Switch(
        value: settings.isEnabled,
        onChanged: (value) {
          context.read<PluginBloc>().add(TogglePlugin(manifest.id));
        },
      ),
      onTap: () {
        final bloc = context.read<PluginBloc>();
        _showPluginDetails(context, bloc);
      },
    );
  }

  IconData _getIconForCapability(String capability) {
    switch (capability) {
      case 'toolbar':
        return Icons.build;
      case 'syntax':
        return Icons.code;
      case 'theme':
        return Icons.palette;
      default:
        return Icons.extension;
    }
  }

  void _showPluginDetails(BuildContext context, PluginBloc bloc) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => _PluginDetailsSheet(
        manifest: manifest,
        settings: settings,
        bloc: bloc,
      ),
    );
  }
}

class _PluginDetailsSheet extends StatelessWidget {
  final PluginManifest manifest;
  final PluginSettings settings;
  final PluginBloc bloc;

  const _PluginDetailsSheet({
    required this.manifest,
    required this.settings,
    required this.bloc,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_getIconForCapability(manifest.capabilities.first)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        manifest.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        'v${manifest.version} · ${manifest.author}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: settings.isEnabled,
                  onChanged: (value) {
                    bloc.add(TogglePlugin(manifest.id));
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              manifest.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: manifest.capabilities
                  .map((c) => Chip(
                        label: Text(_getCapabilityLabel(c)),
                        avatar: Icon(
                          _getIconForCapability(c),
                          size: 16,
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForCapability(String capability) {
    switch (capability) {
      case 'toolbar':
        return Icons.build;
      case 'syntax':
        return Icons.code;
      case 'theme':
        return Icons.palette;
      default:
        return Icons.extension;
    }
  }

  String _getCapabilityLabel(String capability) {
    switch (capability) {
      case 'toolbar':
        return '工具栏';
      case 'syntax':
        return '语法';
      case 'theme':
        return '主题';
      default:
        return capability;
    }
  }
}
