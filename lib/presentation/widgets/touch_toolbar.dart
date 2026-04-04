import 'package:flutter/material.dart';
import '../../core/core.dart';
import '../../domain/domain.dart';

/// 工具栏操作项
class ToolbarAction {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool Function()? isEnabled;
  final bool Function()? isActive;
  final bool isGroupEnd;

  const ToolbarAction({
    required this.icon,
    required this.label,
    this.onTap,
    this.isEnabled,
    this.isActive,
    this.isGroupEnd = false,
  });
}

/// 触控优化工具栏
class TouchToolbar extends StatefulWidget {
  final List<ToolbarAction> actions;
  final HandMode handMode;
  final bool isVisible;

  const TouchToolbar({
    super.key,
    required this.actions,
    this.handMode = HandMode.right,
    this.isVisible = true,
  });

  @override
  State<TouchToolbar> createState() => _TouchToolbarState();
}

class _TouchToolbarState extends State<TouchToolbar> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) {
      return const SizedBox.shrink();
    }

    // 根据手模式调整按钮顺序
    final actions = widget.handMode == HandMode.right
        ? widget.actions
        : widget.actions.reversed.toList();

    return Container(
      height: AppConstants.minTouchTargetSize + 16, // 44 + padding
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: false,
          child: SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            reverse: widget.handMode == HandMode.left,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: _buildActions(context, actions),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActions(BuildContext context, List<ToolbarAction> actions) {
    final widgets = <Widget>[];

    for (int i = 0; i < actions.length; i++) {
      final action = actions[i];
      widgets.add(_ToolbarActionButton(action: action));

      if (action.isGroupEnd && i < actions.length - 1) {
        widgets.add(const _ToolbarDivider());
      }
    }

    return widgets;
  }
}

/// 工具栏按钮
class _ToolbarActionButton extends StatelessWidget {
  final ToolbarAction action;

  const _ToolbarActionButton({required this.action});

  @override
  Widget build(BuildContext context) {
    final isEnabled = action.isEnabled?.call() ?? true;
    final isActive = action.isActive?.call() ?? false;

    return Tooltip(
      message: action.label,
      child: InkWell(
        onTap: isEnabled ? action.onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: AppConstants.minTouchTargetSize, // 44dp 触控热区
          height: AppConstants.minTouchTargetSize,
          alignment: Alignment.center,
          child: Icon(
            action.icon,
            size: 22,
            color: isEnabled
                ? (isActive
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface)
                : Theme.of(context).disabledColor,
          ),
        ),
      ),
    );
  }
}

/// 工具栏分隔符
class _ToolbarDivider extends StatelessWidget {
  const _ToolbarDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
    );
  }
}

/// 键盘感知工具栏包装器
class KeyboardAwareToolbar extends StatelessWidget {
  final Widget child;

  const KeyboardAwareToolbar({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 100),
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: child,
    );
  }
}

/// 工具栏动作工厂
class ToolbarActionFactory {
  static List<ToolbarAction> createMarkdownActions({
    required VoidCallback onBold,
    required VoidCallback onItalic,
    required VoidCallback onTitle,
    required VoidCallback onQuote,
    required VoidCallback onCode,
    required VoidCallback onLink,
    required VoidCallback onFormula,
  }) {
    return [
      ToolbarAction(icon: Icons.format_bold, label: '加粗', onTap: onBold),
      ToolbarAction(icon: Icons.format_italic, label: '斜体', onTap: onItalic),
      ToolbarAction(icon: Icons.title, label: '标题', onTap: onTitle),
      ToolbarAction(icon: Icons.format_quote, label: '引用', onTap: onQuote),
      ToolbarAction(icon: Icons.code, label: '代码', onTap: onCode),
      ToolbarAction(icon: Icons.link, label: '链接', onTap: onLink, isGroupEnd: true),
      ToolbarAction(icon: Icons.functions, label: '公式', onTap: onFormula),
    ];
  }

  static List<ToolbarAction> createLatexActions({
    required VoidCallback onFormula,
  }) {
    return [
      ToolbarAction(icon: Icons.functions, label: '公式', onTap: onFormula),
    ];
  }

  static List<ToolbarAction> createCommonActions({
    required bool canUndo,
    required bool canRedo,
    required VoidCallback onUndo,
    required VoidCallback onRedo,
    required bool showLineNumbers,
    required VoidCallback onToggleLineNumbers,
    required bool wordWrap,
    required VoidCallback onToggleWordWrap,
    required bool isLocked,
    required VoidCallback onToggleLock,
    required VoidCallback onFindReplace,
  }) {
    return [
      ToolbarAction(
        icon: Icons.undo,
        label: '撤销',
        onTap: onUndo,
        isEnabled: () => canUndo,
      ),
      ToolbarAction(
        icon: Icons.redo,
        label: '重做',
        onTap: onRedo,
        isEnabled: () => canRedo,
        isGroupEnd: true,
      ),
      ToolbarAction(
        icon: Icons.search,
        label: '查找替换',
        onTap: onFindReplace,
      ),
      ToolbarAction(
        icon: Icons.list,
        label: '行号',
        onTap: onToggleLineNumbers,
        isActive: () => showLineNumbers,
      ),
      ToolbarAction(
        icon: Icons.wrap_text,
        label: '换行',
        onTap: onToggleWordWrap,
        isActive: () => wordWrap,
      ),
      ToolbarAction(
        icon: Icons.lock_open,
        label: '锁定',
        onTap: onToggleLock,
        isActive: () => isLocked,
      ),
    ];
  }

  /// 创建编辑操作按钮
  static List<ToolbarAction> createEditActions({
    required bool hasSelection,
    required VoidCallback onCut,
    required VoidCallback onCopy,
    required VoidCallback onPaste,
    required VoidCallback onSelectAll,
    required VoidCallback onIndent,
    required VoidCallback onUnindent,
  }) {
    return [
      ToolbarAction(
        icon: Icons.content_cut,
        label: '剪切',
        onTap: onCut,
        isEnabled: () => hasSelection,
      ),
      ToolbarAction(
        icon: Icons.content_copy,
        label: '复制',
        onTap: onCopy,
        isEnabled: () => hasSelection,
      ),
      ToolbarAction(
        icon: Icons.content_paste,
        label: '粘贴',
        onTap: onPaste,
        isGroupEnd: true,
      ),
      ToolbarAction(
        icon: Icons.select_all,
        label: '全选',
        onTap: onSelectAll,
      ),
      ToolbarAction(
        icon: Icons.format_indent_increase,
        label: '缩进',
        onTap: onIndent,
      ),
      ToolbarAction(
        icon: Icons.format_indent_decrease,
        label: '取消缩进',
        onTap: onUnindent,
      ),
    ];
  }

  /// 创建行操作按钮
  static List<ToolbarAction> createLineActions({
    required VoidCallback onDeleteLine,
    required VoidCallback onDuplicateLine,
    required VoidCallback onMoveUp,
    required VoidCallback onMoveDown,
  }) {
    return [
      ToolbarAction(
        icon: Icons.delete_outline,
        label: '删除行',
        onTap: onDeleteLine,
      ),
      ToolbarAction(
        icon: Icons.copy,
        label: '复制行',
        onTap: onDuplicateLine,
      ),
      ToolbarAction(
        icon: Icons.arrow_upward,
        label: '上移行',
        onTap: onMoveUp,
      ),
      ToolbarAction(
        icon: Icons.arrow_downward,
        label: '下移行',
        onTap: onMoveDown,
      ),
    ];
  }

  /// 创建大小写转换按钮
  static List<ToolbarAction> createCaseActions({
    required bool hasSelection,
    required VoidCallback onUpperCase,
    required VoidCallback onLowerCase,
  }) {
    return [
      ToolbarAction(
        icon: Icons.text_fields,
        label: '大写',
        onTap: onUpperCase,
        isEnabled: () => hasSelection,
      ),
      ToolbarAction(
        icon: Icons.text_fields,
        label: '小写',
        onTap: onLowerCase,
        isEnabled: () => hasSelection,
      ),
    ];
  }
}
