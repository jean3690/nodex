import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart' as file_picker;
import '../../blocs/blocs.dart';
import '../../router/router.dart';
import '../../../core/core.dart';
import '../../../domain/domain.dart';
import '../../widgets/markdown_preview.dart';
import '../../widgets/touch_toolbar.dart';
import '../../widgets/latex_preview.dart';
import '../../../core/utils/export_utils.dart';

/// 编辑器页面
class EditorPage extends StatelessWidget {
  final EditorPageArgs? args;

  const EditorPage({super.key, this.args});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EditorBloc(
        fileRepository: context.read<FileRepository>(),
        editorRepository: context.read<EditorRepository>(),
        settingsRepository: context.read<SettingsRepository>(),
      )..add(args?.filePath != null
          ? LoadFile(args!.filePath!)
          : NewFile(args?.fileType ?? FileType.plainText)),
      child: const EditorView(),
    );
  }
}

class EditorView extends StatefulWidget {
  const EditorView({super.key});

  @override
  State<EditorView> createState() => _EditorViewState();
}

class _EditorViewState extends State<EditorView> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final ScrollController _lineNumberScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_syncLineNumberScroll);
  }

  void _syncEditorContent(EditorBlocState state) {
    if (_textController.text != state.editorState.content) {
      final cursorPos = state.editorState.cursorPosition.clamp(0, state.editorState.content.length);
      _textController.value = TextEditingValue(
        text: state.editorState.content,
        selection: TextSelection.collapsed(offset: cursorPos),
      );
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_syncLineNumberScroll);
    _textController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    _lineNumberScrollController.dispose();
    super.dispose();
  }

  void _syncLineNumberScroll() {
    if (_lineNumberScrollController.hasClients) {
      _lineNumberScrollController.jumpTo(_scrollController.offset);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EditorBloc, EditorBlocState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error!)),
          );
        }
        _syncEditorContent(state);
      },
      builder: (context, state) {
        return Scaffold(
          appBar: _buildAppBar(context, state),
          body: _buildBody(context, state),
          bottomSheet: _buildToolbar(context, state),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, EditorBlocState state) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => _onBackPressed(context, state),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            state.editorState.fileName,
            style: const TextStyle(fontSize: 16),
          ),
          if (state.hasUnsavedChanges)
            Text(
              '未保存',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
        ],
      ),
      actions: [
        // 保存按钮
        IconButton(
          icon: const Icon(Icons.save),
          onPressed: state.hasUnsavedChanges
              ? () => _onSave(context, state)
              : null,
        ),
        // 视图切换
        IconButton(
          icon: Icon(_getViewModeIcon(state.editorState.viewMode)),
          onPressed: () => _cycleViewMode(context, state),
        ),
        // 更多选项
        PopupMenuButton<String>(
          onSelected: (value) => _onMenuSelected(context, value, state),
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'save', child: Text('保存')),
            const PopupMenuItem(value: 'save_as', child: Text('另存为')),
            const PopupMenuItem(value: 'encoding', child: Text('编码设置')),
            const PopupMenuItem(value: 'export', child: Text('导出')),
          ],
        ),
      ],
    );
  }

  /// 保存文件（如果没有路径则弹出另存为对话框）
  Future<void> _onSave(BuildContext context, EditorBlocState state) async {
    if (state.editorState.filePath == null) {
      // 新文件，需要选择保存位置
      await _showSaveAs(context);
    } else {
      // 已有路径，直接保存
      context.read<EditorBloc>().add(const SaveFile());
    }
  }

  Widget _buildBody(BuildContext context, EditorBlocState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    switch (state.editorState.viewMode) {
      case EditorViewMode.edit:
        return _buildEditorView(context, state);
      case EditorViewMode.preview:
        return _buildPreviewView(context, state);
      case EditorViewMode.split:
        return _buildSplitView(context, state);
    }
  }

  Widget _buildEditorView(BuildContext context, EditorBlocState state) {
    // 获取设置中的字体大小
    final settingsState = context.watch<SettingsBloc>().state;
    final fontSize = settingsState.settings.fontSize;

    return Stack(
      children: [
        // 行号
        if (state.editorState.showLineNumbers)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: _LineNumberStrip(
              lineCount: state.editorState.content.split('\n').length,
              scrollController: _lineNumberScrollController,
            ),
          ),

        // 编辑器
        TextField(
          controller: _textController,
          focusNode: _focusNode,
          scrollController: _scrollController,
          maxLines: null,
          expands: true,
          textAlignVertical: TextAlignVertical.top,
          readOnly: state.editorState.isLocked,
          style: AppTextStyles.editor.copyWith(
            fontSize: fontSize,
          ),
          decoration: InputDecoration(
            contentPadding: EdgeInsets.only(
              left: state.editorState.showLineNumbers ? 50 : 16,
              top: 16,
              bottom: 16,
              right: 16,
            ),
            border: InputBorder.none,
            hintText: _getHintText(state.editorState.fileType),
          ),
          onChanged: (text) {
            context.read<EditorBloc>().add(UpdateContent(
                  text,
                  cursorPosition: _textController.selection.baseOffset,
                ));
          },
        ),

        // 统计信息
        Positioned(
          right: 16,
          bottom: 80,
          child: Text(
            state.stats,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewView(BuildContext context, EditorBlocState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _PreviewContent(
        content: state.editorState.content,
        fileType: state.editorState.fileType,
      ),
    );
  }

  Widget _buildSplitView(BuildContext context, EditorBlocState state) {
    // 使用设置中的分割比例
    final settingsState = context.watch<SettingsBloc>().state;
    final splitRatio = settingsState.settings.splitRatio;

    return Row(
      children: [
        // 编辑区
        Expanded(
          flex: splitRatio,
          child: _buildEditorView(context, state),
        ),

        // 分割线
        const VerticalDivider(width: 1),

        // 预览区
        Expanded(
          flex: 100 - splitRatio,
          child: _buildPreviewView(context, state),
        ),
      ],
    );
  }

  Widget _buildToolbar(BuildContext context, EditorBlocState state) {
    // 获取手模式设置
    final settingsState = context.watch<SettingsBloc>().state;
    final handMode = settingsState.settings.handMode;

    // 构建工具栏动作
    final actions = <ToolbarAction>[
      // 撤销/重做
      ToolbarAction(
        icon: Icons.undo,
        label: '撤销',
        onTap: () => context.read<EditorBloc>().add(Undo()),
        isEnabled: () => state.canUndo,
      ),
      ToolbarAction(
        icon: Icons.redo,
        label: '重做',
        onTap: () => context.read<EditorBloc>().add(Redo()),
        isEnabled: () => state.canRedo,
        isGroupEnd: true,
      ),
      // 编辑操作
      ToolbarAction(
        icon: Icons.content_cut,
        label: '剪切',
        onTap: () => _onCut(context, state),
        isEnabled: () => state.editorState.hasSelection,
      ),
      ToolbarAction(
        icon: Icons.content_copy,
        label: '复制',
        onTap: () => _onCopy(state),
        isEnabled: () => state.editorState.hasSelection,
      ),
      ToolbarAction(
        icon: Icons.content_paste,
        label: '粘贴',
        onTap: () => _onPaste(context),
        isGroupEnd: true,
      ),
      ToolbarAction(
        icon: Icons.select_all,
        label: '全选',
        onTap: () => context.read<EditorBloc>().add(SelectAll()),
      ),
      ToolbarAction(
        icon: Icons.format_indent_increase,
        label: '缩进',
        onTap: () => context.read<EditorBloc>().add(const Indent()),
      ),
      ToolbarAction(
        icon: Icons.format_indent_decrease,
        label: '取消缩进',
        onTap: () => context.read<EditorBloc>().add(const Indent(unindent: true)),
        isGroupEnd: true,
      ),
    ];

    // Markdown 格式按钮
    if (state.editorState.fileType == FileType.markdown) {
      actions.addAll([
        ToolbarAction(icon: Icons.format_bold, label: '加粗', onTap: () => _insertFormat('**', '**')),
        ToolbarAction(icon: Icons.format_italic, label: '斜体', onTap: () => _insertFormat('*', '*')),
        ToolbarAction(icon: Icons.title, label: '标题', onTap: () => _insertFormat('# ', '')),
        ToolbarAction(icon: Icons.format_quote, label: '引用', onTap: () => _insertFormat('> ', '')),
        ToolbarAction(icon: Icons.code, label: '代码', onTap: () => _insertFormat('`', '`')),
        ToolbarAction(icon: Icons.link, label: '链接', onTap: () => _insertFormat('[', '](url)'), isGroupEnd: true),
      ]);
    }

    // LaTeX 按钮
    if (state.editorState.fileType == FileType.latex ||
        state.editorState.fileType == FileType.markdown) {
      actions.add(
        ToolbarAction(icon: Icons.functions, label: '公式', onTap: () => _insertLaTeX(), isGroupEnd: true),
      );
    }

    // 通用操作
    actions.addAll([
      ToolbarAction(icon: Icons.search, label: '查找替换', onTap: () => _showFindReplace(context)),
      ToolbarAction(
        icon: Icons.list,
        label: '行号',
        onTap: () => context.read<EditorBloc>().add(ToggleLineNumbers()),
        isActive: () => state.editorState.showLineNumbers,
      ),
      ToolbarAction(
        icon: Icons.wrap_text,
        label: '换行',
        onTap: () => context.read<EditorBloc>().add(ToggleWordWrap()),
        isActive: () => state.editorState.wordWrap,
      ),
      ToolbarAction(
        icon: state.editorState.isLocked ? Icons.lock : Icons.lock_open,
        label: '锁定',
        onTap: () => context.read<EditorBloc>().add(ToggleLock()),
        isActive: () => state.editorState.isLocked,
      ),
    ]);

    return KeyboardAwareToolbar(
      child: TouchToolbar(
        actions: actions,
        handMode: handMode,
        isVisible: !state.editorState.isLocked,
      ),
    );
  }

  /// 剪切操作
  void _onCut(BuildContext context, EditorBlocState state) {
    if (!state.editorState.hasSelection) return;

    final selectedText = state.editorState.selectedText;
    Clipboard.setData(ClipboardData(text: selectedText));
    context.read<EditorBloc>().add(CutText());
  }

  /// 复制操作
  void _onCopy(EditorBlocState state) {
    if (!state.editorState.hasSelection) return;

    final selectedText = state.editorState.selectedText;
    Clipboard.setData(ClipboardData(text: selectedText));
  }

  /// 粘贴操作
  Future<void> _onPaste(BuildContext context) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && context.mounted) {
      context.read<EditorBloc>().add(PasteText(data!.text!));
    }
  }

  void _onBackPressed(BuildContext context, EditorBlocState state) {
    if (state.hasUnsavedChanges) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('未保存的更改'),
          content: const Text('是否保存当前更改？'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('不保存'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<EditorBloc>().add(const SaveFile());
                Navigator.pop(context);
              },
              child: const Text('保存'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
          ],
        ),
      );
    } else {
      Navigator.pop(context);
    }
  }

  void _cycleViewMode(BuildContext context, EditorBlocState state) {
    final modes = EditorViewMode.values;
    final currentIndex = modes.indexOf(state.editorState.viewMode);
    final nextIndex = (currentIndex + 1) % modes.length;
    context.read<EditorBloc>().add(SetViewMode(modes[nextIndex]));
  }

  void _onMenuSelected(
    BuildContext context,
    String value,
    EditorBlocState state,
  ) {
    switch (value) {
      case 'save':
        _onSave(context, state);
        break;
      case 'save_as':
        _showSaveAs(context);
        break;
      case 'encoding':
        _showEncodingDialog(context, state);
        break;
      case 'export':
        _showExportDialog(context);
        break;
    }
  }

  void _insertFormat(String prefix, String suffix) {
    final text = _textController.text;
    final selection = _textController.selection;
    final start = selection.start;
    final end = selection.end;

    String newText;
    int newCursorPos;

    if (start == end) {
      // 无选中，插入占位符
      newText = '${text.substring(0, start)}$prefix文本$suffix${text.substring(start)}';
      newCursorPos = start + prefix.length;
    } else {
      // 有选中，包裹选中内容
      final selectedText = text.substring(start, end);
      newText = text.substring(0, start) +
          prefix +
          selectedText +
          suffix +
          text.substring(end);
      newCursorPos = start + prefix.length + selectedText.length + suffix.length;
    }

    context.read<EditorBloc>().add(UpdateContent(
          newText,
          cursorPosition: newCursorPos,
        ));
  }

  void _insertLaTeX() {
    final bloc = context.read<EditorBloc>();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('常用公式', style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _LatexTemplateChip(
                  label: '分数',
                  template: r'\frac{a}{b}',
                  onTap: (template) => _insertTemplate(bloc, template),
                ),
                _LatexTemplateChip(
                  label: '平方根',
                  template: r'\sqrt{x}',
                  onTap: (template) => _insertTemplate(bloc, template),
                ),
                _LatexTemplateChip(
                  label: '积分',
                  template: r'\int_{a}^{b} f(x) dx',
                  onTap: (template) => _insertTemplate(bloc, template),
                ),
                _LatexTemplateChip(
                  label: '求和',
                  template: r'\sum_{i=1}^{n} x_i',
                  onTap: (template) => _insertTemplate(bloc, template),
                ),
                _LatexTemplateChip(
                  label: '矩阵',
                  template: r'\begin{matrix} a & b \\ c & d \end{matrix}',
                  onTap: (template) => _insertTemplate(bloc, template),
                ),
                _LatexTemplateChip(
                  label: '方程组',
                  template: r'\begin{cases} x + y = 1 \\ x - y = 0 \end{cases}',
                  onTap: (template) => _insertTemplate(bloc, template),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _insertTemplate(EditorBloc bloc, String template) {
    final position = bloc.state.editorState.cursorPosition;
    bloc.add(InsertText(template, position));
  }

  void _showFindReplace(BuildContext context) {
    final bloc = context.read<EditorBloc>();
    final findController = TextEditingController();
    final replaceController = TextEditingController();
    bool caseSensitive = false;
    bool wholeWord = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: findController,
                  decoration: const InputDecoration(
                    hintText: '查找',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: replaceController,
                  decoration: const InputDecoration(
                    hintText: '替换',
                    prefixIcon: Icon(Icons.find_replace),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Checkbox(
                      value: caseSensitive,
                      onChanged: (v) => setState(() => caseSensitive = v!),
                    ),
                    const Text('区分大小写'),
                    const SizedBox(width: 16),
                    Checkbox(
                      value: wholeWord,
                      onChanged: (v) => setState(() => wholeWord = v!),
                    ),
                    const Text('全词匹配'),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        bloc.add(ReplaceText(
                          query: findController.text,
                          replacement: replaceController.text,
                          caseSensitive: caseSensitive,
                          wholeWord: wholeWord,
                        ));
                      },
                      child: const Text('替换'),
                    ),
                    TextButton(
                      onPressed: () {
                        bloc.add(ReplaceText(
                          query: findController.text,
                          replacement: replaceController.text,
                          caseSensitive: caseSensitive,
                          wholeWord: wholeWord,
                          replaceAll: true,
                        ));
                      },
                      child: const Text('全部替换'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      findController.dispose();
      replaceController.dispose();
    });
  }

  Future<void> _showSaveAs(BuildContext context) async {
    final state = context.read<EditorBloc>().state;
    final fileRepository = context.read<FileRepository>();

    String? outputPath = await file_picker.FilePicker.platform.saveFile(
      dialogTitle: '另存为',
      fileName: state.editorState.fileName,
    );

    if (outputPath == null || !context.mounted) return;

    try {
      await fileRepository.saveFile(
        outputPath,
        state.editorState.content,
        encoding: state.editorState.encoding,
      );

      // 更新文件路径
      if (context.mounted) {
        context.read<EditorBloc>().add(SaveFile(newPath: outputPath));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已保存到: $outputPath')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存失败: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _showEncodingDialog(BuildContext context, EditorBlocState state) {
    final grouped = EncodingUtils.getGroupedEncodings();

    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: grouped.entries.map((group) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      group.key,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ),
                  ...group.value.map((encoding) => ListTile(
                        dense: true,
                        title: Text(EncodingUtils.getEncodingDisplayName(encoding)),
                        trailing: state.editorState.encoding == encoding
                            ? Icon(
                                Icons.check,
                                color: Theme.of(context).colorScheme.primary,
                              )
                            : null,
                        onTap: () {
                          Navigator.pop(ctx);
                          context.read<EditorBloc>().add(SetEncoding(encoding));
                        },
                      )),
                  const Divider(height: 1),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _showExportDialog(BuildContext context) async {
    final state = context.read<EditorBloc>().state;
    final fileType = state.editorState.fileType;
    final supportedFormats = ExportUtils.getSupportedFormats(fileType);

    // 如果只有一种格式，直接导出
    if (supportedFormats.length == 1) {
      await _performExport(context, state, ExportFormat.original);
      return;
    }

    // 显示格式选择对话框
    final format = await showModalBottomSheet<ExportFormat>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('保持原格式'),
              subtitle: Text(_getExtensionString(fileType)),
              onTap: () => Navigator.pop(ctx, ExportFormat.original),
            ),
            if (supportedFormats.contains(ExportFormat.html))
              ListTile(
                leading: const Icon(Icons.html),
                title: const Text('导出为 HTML'),
                subtitle: const Text('.html'),
                onTap: () => Navigator.pop(ctx, ExportFormat.html),
              ),
            if (supportedFormats.contains(ExportFormat.plainText))
              ListTile(
                leading: const Icon(Icons.text_snippet),
                title: const Text('导出为纯文本'),
                subtitle: const Text('.txt'),
                onTap: () => Navigator.pop(ctx, ExportFormat.plainText),
              ),
          ],
        ),
      ),
    );

    if (format != null && context.mounted) {
      await _performExport(context, state, format);
    }
  }

  Future<void> _performExport(
    BuildContext context,
    EditorBlocState state,
    ExportFormat format,
  ) async {
    final fileRepository = context.read<FileRepository>();

    try {
      String? outputPath = await file_picker.FilePicker.platform.saveFile(
        dialogTitle: '导出文件',
        fileName: state.editorState.fileName,
      );

      if (outputPath == null) return;

      // 添加正确的扩展名
      final ext = ExportUtils.getExportExtension(format, state.editorState.fileType);
      if (!outputPath.toLowerCase().endsWith(ext)) {
        outputPath += ext;
      }

      // 获取导出内容
      String content = state.editorState.content;
      if (format == ExportFormat.html) {
        if (state.editorState.fileType == FileType.markdown) {
          content = ExportUtils.markdownToHtml(content, title: state.editorState.fileName);
        } else if (state.editorState.fileType == FileType.latex) {
          content = ExportUtils.latexToHtml(content, title: state.editorState.fileName);
        }
      }

      // 保存文件
      await fileRepository.saveFile(outputPath, content);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已导出到: $outputPath')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('导出失败: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  
  String _getExtensionString(FileType type) {
    switch (type) {
      case FileType.markdown:
        return '.md';
      case FileType.latex:
        return '.tex';
      case FileType.html:
        return '.html';
      case FileType.xml:
        return '.xml';
      case FileType.json:
        return '.json';
      case FileType.yaml:
        return '.yaml';
      case FileType.csv:
        return '.csv';
      case FileType.log:
        return '.log';
      case FileType.config:
        return '.conf';
      case FileType.plainText:
        return '.txt';
    }
  }

  IconData _getViewModeIcon(EditorViewMode mode) {
    switch (mode) {
      case EditorViewMode.edit:
        return Icons.edit;
      case EditorViewMode.preview:
        return Icons.visibility;
      case EditorViewMode.split:
        return Icons.view_column;
    }
  }

  String _getHintText(FileType type) {
    switch (type) {
      case FileType.markdown:
        return '开始输入 Markdown 内容...';
      case FileType.latex:
        return '开始输入 LaTeX 内容...';
      case FileType.html:
        return '开始输入 HTML 内容...';
      case FileType.xml:
        return '开始输入 XML 内容...';
      case FileType.json:
        return '开始输入 JSON 内容...';
      case FileType.yaml:
        return '开始输入 YAML 内容...';
      case FileType.csv:
        return '开始输入 CSV 内容...';
      case FileType.log:
        return '开始输入日志内容...';
      case FileType.config:
        return '开始输入配置内容...';
      case FileType.plainText:
        return '开始输入文本内容...';
    }
  }
}

/// 行号条
class _LineNumberStrip extends StatelessWidget {
  final int lineCount;
  final ScrollController? scrollController;

  const _LineNumberStrip({
    required this.lineCount,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    // 计算行高，与编辑器保持一致
    const lineHeight = 16.0 * 1.6; // fontSize * height

    return Container(
      width: 50,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: ListView.builder(
        controller: scrollController,
        itemCount: lineCount,
        itemBuilder: (context, index) => Container(
          height: lineHeight,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 8),
          child: Text(
            '${index + 1}',
            style: AppTextStyles.lineNumber,
          ),
        ),
      ),
    );
  }
}

/// LaTeX 模板芯片
class _LatexTemplateChip extends StatelessWidget {
  final String label;
  final String template;
  final ValueChanged<String> onTap;

  const _LatexTemplateChip({
    required this.label,
    required this.template,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: () => onTap(template),
    );
  }
}

/// 预览内容
class _PreviewContent extends StatelessWidget {
  final String content;
  final FileType fileType;

  const _PreviewContent({
    required this.content,
    required this.fileType,
  });

  @override
  Widget build(BuildContext context) {
    switch (fileType) {
      case FileType.markdown:
        return _MarkdownPreview(content: content);
      case FileType.latex:
        return _LatexPreview(content: content);
      case FileType.html:
        return _HtmlPreview(content: content);
      case FileType.json:
        return _JsonPreview(content: content);
      case FileType.xml:
      case FileType.yaml:
      case FileType.csv:
      case FileType.log:
      case FileType.config:
      case FileType.plainText:
        return SelectableText(
          content,
          style: AppTextStyles.editor,
        );
    }
  }
}

/// Markdown 预览
class _MarkdownPreview extends StatelessWidget {
  final String content;

  const _MarkdownPreview({required this.content});

  @override
  Widget build(BuildContext context) {
    return HighlightMarkdown(
      data: content,
      selectable: true,
      onTapLink: (text, href, title) {
        // TODO: 处理链接点击
      },
    );
  }
}

/// LaTeX 预览
class _LatexPreview extends StatelessWidget {
  final String content;

  const _LatexPreview({required this.content});

  @override
  Widget build(BuildContext context) {
    return LatexPreview(
      content: content,
      textStyle: AppTextStyles.editor,
    );
  }
}

/// HTML 预览 (简单实现)
class _HtmlPreview extends StatelessWidget {
  final String content;

  const _HtmlPreview({required this.content});

  @override
  Widget build(BuildContext context) {
    // 简单实现：直接显示源码
    // TODO: 可以使用 webview 或 flutter_html 来渲染
    return SelectableText(
      content,
      style: AppTextStyles.editor.copyWith(
        fontFamily: 'JetBrainsMono',
      ),
    );
  }
}

/// JSON 预览
class _JsonPreview extends StatelessWidget {
  final String content;

  const _JsonPreview({required this.content});

  @override
  Widget build(BuildContext context) {
    try {
      // 解析并格式化 JSON
      final decoded = jsonDecode(content);
      final formatted = const JsonEncoder.withIndent('  ').convert(decoded);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SelectableText(
          formatted,
          style: AppTextStyles.editor.copyWith(
            fontFamily: 'JetBrainsMono',
          ),
        ),
      );
    } catch (_) {
      // 解析失败，显示原文
      return SelectableText(
        content,
        style: AppTextStyles.editor,
      );
    }
  }
}
