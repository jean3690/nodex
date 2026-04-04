import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

/// LaTeX 内容渲染组件
class LatexPreview extends StatelessWidget {
  final String content;
  final TextStyle? textStyle;
  final double fontSize;

  const LatexPreview({
    super.key,
    required this.content,
    this.textStyle,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final blocks = _parseLatex(content);
    final defaultTextStyle = textStyle ?? Theme.of(context).textTheme.bodyMedium;

    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: blocks.map((block) {
          if (block.isMath) {
            return _buildMathBlock(context, block);
          } else {
            return _buildTextBlock(context, block, defaultTextStyle);
          }
        }).toList(),
      ),
    );
  }

  Widget _buildMathBlock(BuildContext context, _LatexBlock block) {
    final mathStyle = block.isBlock ? MathStyle.display : MathStyle.text;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: block.isBlock ? 8 : 0,
      ),
      child: Center(
        child: Math.tex(
          block.content,
          mathStyle: mathStyle,
          textStyle: TextStyle(fontSize: fontSize),
          onErrorFallback: (error) {
            return Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '公式错误: $error',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: fontSize * 0.8,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextBlock(
    BuildContext context,
    _LatexBlock block,
    TextStyle? defaultStyle,
  ) {
    if (block.content.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        block.content,
        style: defaultStyle?.copyWith(fontSize: fontSize, height: 1.6),
      ),
    );
  }

  /// 解析 LaTeX 内容，识别公式块
  List<_LatexBlock> _parseLatex(String text) {
    final blocks = <_LatexBlock>[];

    // 匹配块级公式 $$...$$
    final blockMathRegex = RegExp(r'\$\$(.*?)\$\$', dotAll: true);

    String remainingText = text;

    // 先处理块级公式
    while (remainingText.isNotEmpty) {
      // 查找块级公式
      final blockMatch = blockMathRegex.firstMatch(remainingText);

      if (blockMatch != null) {
        // 添加公式前的文本
        if (blockMatch.start > 0) {
          final beforeText = remainingText.substring(0, blockMatch.start);
          blocks.addAll(_parseInlineMath(beforeText));
        }

        // 添加块级公式
        blocks.add(_LatexBlock(
          content: blockMatch.group(1)?.trim() ?? '',
          isMath: true,
          isBlock: true,
        ));

        remainingText = remainingText.substring(blockMatch.end);
      } else {
        // 没有更多块级公式，处理剩余文本中的行内公式
        blocks.addAll(_parseInlineMath(remainingText));
        break;
      }
    }

    return blocks;
  }

  /// 解析行内公式
  List<_LatexBlock> _parseInlineMath(String text) {
    final blocks = <_LatexBlock>[];
    final inlineMathRegex = RegExp(r'\$(.+?)\$');

    int currentIndex = 0;

    for (final match in inlineMathRegex.allMatches(text)) {
      // 添加公式前的文本
      if (match.start > currentIndex) {
        blocks.add(_LatexBlock(
          content: text.substring(currentIndex, match.start),
          isMath: false,
          isBlock: false,
        ));
      }

      // 添加行内公式
      blocks.add(_LatexBlock(
        content: match.group(1)?.trim() ?? '',
        isMath: true,
        isBlock: false,
      ));

      currentIndex = match.end;
    }

    // 添加剩余文本
    if (currentIndex < text.length) {
      blocks.add(_LatexBlock(
        content: text.substring(currentIndex),
        isMath: false,
        isBlock: false,
      ));
    }

    return blocks;
  }
}

/// LaTeX 块
class _LatexBlock {
  final String content;
  final bool isMath;
  final bool isBlock;

  const _LatexBlock({
    required this.content,
    required this.isMath,
    required this.isBlock,
  });
}

/// 混合渲染文本和公式的行组件
class LatexText extends StatelessWidget {
  final String text;
  final TextStyle? textStyle;
  final double fontSize;

  const LatexText({
    super.key,
    required this.text,
    this.textStyle,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final blocks = _parseInlineMath(text);
    final defaultStyle = textStyle ?? Theme.of(context).textTheme.bodyMedium;

    if (blocks.length == 1 && !blocks.first.isMath) {
      return Text(text, style: defaultStyle?.copyWith(fontSize: fontSize));
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: blocks.map((block) {
        if (block.isMath) {
          return Math.tex(
            block.content,
            mathStyle: MathStyle.text,
            textStyle: TextStyle(fontSize: fontSize * 0.9),
          );
        } else {
          return Text(
            block.content,
            style: defaultStyle?.copyWith(fontSize: fontSize),
          );
        }
      }).toList(),
    );
  }

  List<_LatexBlock> _parseInlineMath(String text) {
    final blocks = <_LatexBlock>[];
    final inlineMathRegex = RegExp(r'\$(.+?)\$');
    int currentIndex = 0;

    for (final match in inlineMathRegex.allMatches(text)) {
      if (match.start > currentIndex) {
        blocks.add(_LatexBlock(
          content: text.substring(currentIndex, match.start),
          isMath: false,
          isBlock: false,
        ));
      }

      blocks.add(_LatexBlock(
        content: match.group(1)?.trim() ?? '',
        isMath: true,
        isBlock: false,
      ));

      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      blocks.add(_LatexBlock(
        content: text.substring(currentIndex),
        isMath: false,
        isBlock: false,
      ));
    }

    return blocks;
  }
}
