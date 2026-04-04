import 'package:flutter/material.dart';
import '../../core/core.dart';

/// 编码选择器
class EncodingSelector extends StatelessWidget {
  final String currentEncoding;
  final ValueChanged<String> onEncodingSelected;

  const EncodingSelector({
    super.key,
    required this.currentEncoding,
    required this.onEncodingSelected,
  });

  @override
  Widget build(BuildContext context) {
    final grouped = EncodingUtils.getGroupedEncodings();

    return AlertDialog(
      title: const Text('选择编码'),
      contentPadding: const EdgeInsets.only(top: 16, bottom: 0),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: grouped.entries.map((group) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Text(
                      group.key,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  ...group.value.map((encoding) => ListTile(
                        dense: true,
                        title: Text(EncodingUtils.getEncodingDisplayName(encoding)),
                        trailing: currentEncoding == encoding
                            ? Icon(
                                Icons.check,
                                color: Theme.of(context).colorScheme.primary,
                              )
                            : null,
                        onTap: () => onEncodingSelected(encoding),
                      )),
                  const Divider(height: 1),
                ],
              );
            }).toList(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
      ],
    );
  }
}

/// 编码状态指示器
class EncodingIndicator extends StatelessWidget {
  final String encoding;
  final double? confidence;
  final VoidCallback? onTap;

  const EncodingIndicator({
    super.key,
    required this.encoding,
    this.confidence,
    this.onTap,
  });

  bool get isLowConfidence => confidence != null && confidence! < 0.8;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isLowConfidence
              ? Theme.of(context).colorScheme.errorContainer.withAlpha(50)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isLowConfidence
                ? Theme.of(context).colorScheme.error.withAlpha(100)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              EncodingUtils.getEncodingDisplayName(encoding),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (isLowConfidence) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.warning_amber,
                size: 14,
                color: Theme.of(context).colorScheme.error,
              ),
            ],
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              size: 16,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(150),
            ),
          ],
        ),
      ),
    );
  }
}

/// 显示编码选择对话框
Future<String?> showEncodingSelector(
  BuildContext context, {
  required String currentEncoding,
}) async {
  return await showDialog<String>(
    context: context,
    builder: (context) => EncodingSelector(
      currentEncoding: currentEncoding,
      onEncodingSelected: (encoding) {
        Navigator.pop(context, encoding);
      },
    ),
  );
}
