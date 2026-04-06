import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart' as file_picker;
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../blocs/blocs.dart';
import '../../router/router.dart';
import '../../../core/core.dart';
import '../../../domain/domain.dart';

/// 首页 - 文件管理页
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FileManagerBloc(
        context.read<FileRepository>(),
      )..add(LoadFiles('')),
      child: const HomeView(),
    );
  }
}

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            tooltip: '导入文件',
            onPressed: () => _importFiles(),
          ),
        ],
      ),
      body: BlocConsumer<FileManagerBloc, FileManagerState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error!),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // 搜索栏
              _SearchBar(
                query: state.searchQuery,
                onSearch: (query) {
                  context.read<FileManagerBloc>().add(SearchFiles(query));
                },
              ),

              // 文件列表
              Expanded(
                child: state.filteredFiles.isEmpty
                    ? const _EmptyState()
                    : _FileList(files: state.filteredFiles),
              ),
            ],
          );
        },
      ),

      // 底部新建按钮 (FAB)
      floatingActionButton: const _CreateButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Future<void> _importFiles() async {
    try {
      final result = await file_picker.FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: file_picker.FileType.custom,
        allowedExtensions: ['md', 'tex', 'txt', 'html', 'htm', 'xml', 'json', 'yaml', 'yml', 'csv', 'log', 'ini', 'cfg', 'conf'],
      );

      if (!mounted) return;

      if (result != null && result.files.isNotEmpty) {
        final paths = result.files
            .where((f) => f.path != null)
            .map((f) => f.path!)
            .toList();

        if (paths.isNotEmpty) {
          context.read<FileManagerBloc>().add(ImportFiles(paths));

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('正在导入文件...'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('导入失败: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}

/// 搜索栏
class _SearchBar extends StatelessWidget {
  final String query;
  final ValueChanged<String> onSearch;

  const _SearchBar({
    required this.query,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        onChanged: onSearch,
        decoration: InputDecoration(
          hintText: '搜索文件...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: query.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => onSearch(''),
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
        ),
      ),
    );
  }
}

/// 文件列表
class _FileList extends StatelessWidget {
  final List<FileItem> files;

  const _FileList({required this.files});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: files.length,
      itemBuilder: (context, index) {
        final file = files[index];
        return _FileListItem(file: file);
      },
    );
  }
}

/// 文件列表项（支持滑动删除）
class _FileListItem extends StatelessWidget {
  final FileItem file;

  const _FileListItem({required this.file});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Slidable(
        key: ValueKey(file.id),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => _confirmDelete(context),
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: '删除',
              borderRadius: BorderRadius.circular(12),
            ),
          ],
        ),
        child: Card(
          child: ListTile(
            leading: _FileIcon(type: file.type, isFolder: file.isFolder),
            title: Row(
              children: [
                if (file.isFavorite)
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(Icons.star, color: AppColors.favorite, size: 16),
                  ),
                Expanded(
                  child: Text(
                    file.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _FileTypeTag(type: file.type),
              ],
            ),
            subtitle: Text(
              _formatDate(file.modifiedTime),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () => _showOptions(context),
            ),
            onTap: () => _onTap(context),
            onLongPress: () => _onLongPress(context),
          ),
        ),
      ),
    );
  }

  void _onTap(BuildContext context) {
    if (file.isFolder) {
      context.read<FileManagerBloc>().add(NavigateToDirectory(file.path));
    } else {
      AppRouter.goToEditor(context, filePath: file.path);
    }
  }

  void _onLongPress(BuildContext context) {
    // 进入多选模式
    context.read<FileManagerBloc>().add(const ToggleMultiSelect());
    context.read<FileManagerBloc>().add(ToggleMultiSelect(fileId: file.id));
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除 "${file.name}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<FileManagerBloc>().add(DeleteFile(file.path));
            },
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('重命名'),
              onTap: () {
                Navigator.pop(ctx);
                _showRenameDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.drive_file_move_outline),
              title: const Text('移动到'),
              onTap: () {
                Navigator.pop(ctx);
                _showMoveDialog(context);
              },
            ),
            ListTile(
              leading: Icon(
                file.isFavorite ? Icons.star_border : Icons.star,
              ),
              title: Text(file.isFavorite ? '取消收藏' : '收藏'),
              onTap: () {
                Navigator.pop(ctx);
                context.read<FileManagerBloc>().add(ToggleFavorite(file.path));
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('删除', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(ctx);
                _showDeleteConfirm(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMoveDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => _FolderPickerPage(
          currentPath: file.path,
          onFolderSelected: (targetPath) {
            // 后台移动，显示提示
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('正在移动...'),
                duration: Duration(seconds: 1),
              ),
            );
            context.read<FileManagerBloc>().add(
                  MoveFile(file.path, targetPath),
                );
          },
        ),
      ),
    );
  }

  void _showRenameDialog(BuildContext context) {
    final controller = TextEditingController(text: file.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('重命名'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: '输入新文件名'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              controller.dispose();
            },
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<FileManagerBloc>().add(
                    RenameFile(file.path, controller.text),
                  );
              controller.dispose();
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除 "${file.name}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<FileManagerBloc>().add(DeleteFile(file.path));
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return '今天 ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return '昨天';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}天前';
    } else {
      return '${date.month}/${date.day}';
    }
  }
}

/// 文件图标
class _FileIcon extends StatelessWidget {
  final FileType type;
  final bool isFolder;

  const _FileIcon({
    required this.type,
    this.isFolder = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isFolder) {
      return const Icon(Icons.folder, color: AppColors.warning, size: 32);
    }

    IconData iconData;
    Color color;

    switch (type) {
      case FileType.markdown:
        iconData = Icons.description;
        color = AppColors.markdownColor;
        break;
      case FileType.latex:
        iconData = Icons.functions;
        color = AppColors.latexColor;
        break;
      case FileType.html:
        iconData = Icons.html;
        color = Colors.orange;
        break;
      case FileType.xml:
        iconData = Icons.code;
        color = Colors.deepOrange;
        break;
      case FileType.json:
        iconData = Icons.data_object;
        color = Colors.blue;
        break;
      case FileType.yaml:
        iconData = Icons.settings;
        color = Colors.teal;
        break;
      case FileType.csv:
        iconData = Icons.table_chart;
        color = Colors.green;
        break;
      case FileType.log:
        iconData = Icons.receipt_long;
        color = Colors.brown;
        break;
      case FileType.config:
        iconData = Icons.tune;
        color = Colors.indigo;
        break;
      case FileType.plainText:
        iconData = Icons.article;
        color = AppColors.textColor;
    }

    return Icon(iconData, color: color, size: 32);
  }
}

/// 文件类型标签
class _FileTypeTag extends StatelessWidget {
  final FileType type;

  const _FileTypeTag({required this.type});

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;

    switch (type) {
      case FileType.markdown:
        label = 'MD';
        color = AppColors.markdownColor;
        break;
      case FileType.latex:
        label = 'TEX';
        color = AppColors.latexColor;
        break;
      case FileType.html:
        label = 'HTML';
        color = Colors.orange;
        break;
      case FileType.xml:
        label = 'XML';
        color = Colors.deepOrange;
        break;
      case FileType.json:
        label = 'JSON';
        color = Colors.blue;
        break;
      case FileType.yaml:
        label = 'YAML';
        color = Colors.teal;
        break;
      case FileType.csv:
        label = 'CSV';
        color = Colors.green;
        break;
      case FileType.log:
        label = 'LOG';
        color = Colors.brown;
        break;
      case FileType.config:
        label = 'CFG';
        color = Colors.indigo;
        break;
      case FileType.plainText:
        label = 'TXT';
        color = AppColors.textColor;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// 空状态
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            '暂无文件',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          Text(
            '点击右下角按钮创建新文件',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

/// 新建按钮
class _CreateButton extends StatelessWidget {
  const _CreateButton();

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _showCreateOptions(context),
      child: const Icon(Icons.add),
    );
  }

  void _showCreateOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.description, color: AppColors.markdownColor),
                title: const Text('新建 Markdown 文件'),
                onTap: () {
                  Navigator.pop(ctx);
                  _createFile(context, FileType.markdown);
                },
              ),
              ListTile(
                leading: const Icon(Icons.functions, color: AppColors.latexColor),
                title: const Text('新建 LaTeX 文件'),
                onTap: () {
                  Navigator.pop(ctx);
                  _createFile(context, FileType.latex);
                },
              ),
              ListTile(
                leading: Icon(Icons.html, color: Colors.orange),
                title: const Text('新建 HTML 文件'),
                onTap: () {
                  Navigator.pop(ctx);
                  _createFile(context, FileType.html);
                },
              ),
              ListTile(
                leading: Icon(Icons.data_object, color: Colors.blue),
                title: const Text('新建 JSON 文件'),
                onTap: () {
                  Navigator.pop(ctx);
                  _createFile(context, FileType.json);
                },
              ),
              ListTile(
                leading: Icon(Icons.settings, color: Colors.teal),
                title: const Text('新建 YAML 文件'),
                onTap: () {
                  Navigator.pop(ctx);
                  _createFile(context, FileType.yaml);
                },
              ),
              ListTile(
                leading: const Icon(Icons.article, color: AppColors.textColor),
                title: const Text('新建纯文本文件'),
                onTap: () {
                  Navigator.pop(ctx);
                  _createFile(context, FileType.plainText);
                },
              ),
              ListTile(
                leading: const Icon(Icons.folder, color: AppColors.warning),
                title: const Text('新建文件夹'),
                onTap: () {
                  Navigator.pop(ctx);
                  _createFolder(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _createFile(BuildContext context, FileType type) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('新建文件'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: '输入文件名'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              controller.dispose();
            },
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (controller.text.isNotEmpty) {
                context.read<FileManagerBloc>().add(
                      CreateFile(controller.text, type),
                    );
              }
              controller.dispose();
            },
            child: const Text('创建'),
          ),
        ],
      ),
    );
  }

  void _createFolder(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('新建文件夹'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: '输入文件夹名'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              controller.dispose();
            },
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (controller.text.isNotEmpty) {
                context.read<FileManagerBloc>().add(
                      CreateFolder(controller.text),
                    );
              }
              controller.dispose();
            },
            child: const Text('创建'),
          ),
        ],
      ),
    );
  }
}

/// 文件夹选择器页面
class _FolderPickerPage extends StatelessWidget {
  final String currentPath;
  final Function(String) onFolderSelected;

  const _FolderPickerPage({
    required this.currentPath,
    required this.onFolderSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FileManagerBloc(
        context.read<FileRepository>(),
      )..add(const LoadFiles()),
      child: _FolderPickerView(
        currentPath: currentPath,
        onFolderSelected: onFolderSelected,
      ),
    );
  }
}

class _FolderPickerView extends StatelessWidget {
  final String currentPath;
  final Function(String) onFolderSelected;

  const _FolderPickerView({
    required this.currentPath,
    required this.onFolderSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('选择目标文件夹'),
        actions: [
          TextButton(
            onPressed: () {
              final state = context.read<FileManagerBloc>().state;
              Navigator.pop(context);
              onFolderSelected(state.currentDirectory);
            },
            child: const Text('移动到这里'),
          ),
        ],
      ),
      body: BlocBuilder<FileManagerBloc, FileManagerState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final folders = state.files.where((f) => f.isFolder).toList();
          final canNavigateUp = state.currentDirectory.isNotEmpty;

          return Column(
            children: [
              // 当前路径
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Text(
                  state.currentDirectory.isEmpty ? '根目录' : state.currentDirectory,
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // 返回上级
              if (canNavigateUp)
                ListTile(
                  leading: const Icon(Icons.arrow_upward),
                  title: const Text('..'),
                  onTap: () {
                    context.read<FileManagerBloc>().add(NavigateUp());
                  },
                ),
              // 文件夹列表
              Expanded(
                child: folders.isEmpty
                    ? const Center(child: Text('此位置没有文件夹'))
                    : ListView.builder(
                        itemCount: folders.length,
                        itemBuilder: (context, index) {
                          final folder = folders[index];
                          final isCurrentItem = folder.path == currentPath;
                          final isChildOfCurrent = currentPath.startsWith(folder.path);

                          return ListTile(
                            leading: Icon(
                              Icons.folder,
                              color: isCurrentItem
                                  ? Theme.of(context).disabledColor
                                  : AppColors.warning,
                            ),
                            title: Text(
                              folder.name,
                              style: isCurrentItem
                                  ? TextStyle(color: Theme.of(context).disabledColor)
                                  : null,
                            ),
                            enabled: !isCurrentItem && !isChildOfCurrent,
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: isCurrentItem || isChildOfCurrent
                                ? null
                                : () {
                                    context.read<FileManagerBloc>().add(
                                          NavigateToDirectory(folder.path),
                                        );
                                  },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      // 新建文件夹按钮
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createNewFolder(context),
        child: const Icon(Icons.create_new_folder_outlined),
      ),
    );
  }

  void _createNewFolder(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('新建文件夹'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: '输入文件夹名'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              controller.dispose();
            },
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (controller.text.isNotEmpty) {
                context.read<FileManagerBloc>().add(
                      CreateFolder(controller.text),
                    );
              }
              controller.dispose();
            },
            child: const Text('创建'),
          ),
        ],
      ),
    );
  }
}
