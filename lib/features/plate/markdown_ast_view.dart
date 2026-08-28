import 'package:atlas/design/primitives/term_chip.dart';
import 'package:atlas/design/primitives/worked_block.dart' as design;
import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:atlas/domain/content/content_block.dart';
import 'package:atlas/domain/content/inline_node.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

/// Renders a pre-parsed tier body (docs/ARCHITECTURE.md §5) into widgets.
/// The app never runs a markdown *parser* here — only this AST-to-widget
/// step, which is cheap.
class MarkdownAstView extends StatelessWidget {
  const MarkdownAstView({
    required this.blocks,
    required this.isTermResolved,
    required this.onTermTap,
    required this.labBuilder,
    super.key,
    this.registerAnchor,
  });

  final List<ContentBlock> blocks;
  final bool Function(String topicId) isTermResolved;
  final void Function(String topicId) onTermTap;
  final Widget Function(String labId) labBuilder;
  final void Function(String anchorId, GlobalKey key)? registerAnchor;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final block in blocks) ...[
          _buildBlock(context, block, tokens),
          SizedBox(height: tokens.spacing.s16),
        ],
      ],
    );
  }

  Widget _buildBlock(
    BuildContext context,
    ContentBlock block,
    AtlasTokens tokens,
  ) {
    return switch (block) {
      HeadingBlock() => _buildHeading(context, block, tokens),
      ParagraphBlock() => Text.rich(
        TextSpan(
          children: _inlineSpans(
            context,
            block.spans,
            tokens,
            tokens.typography.body,
          ),
        ),
      ),
      BulletListBlock() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in block.items)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.spacing.s4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('—  ', style: tokens.typography.body),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: _inlineSpans(
                          context,
                          item,
                          tokens,
                          tokens.typography.body,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      CodeBlock() => Container(
        width: double.infinity,
        padding: EdgeInsets.all(tokens.spacing.s12),
        color: tokens.colors.surfaceInset,
        child: Text(block.code, style: tokens.typography.code),
      ),
      DisplayMathBlock() => Center(
        child: Math.tex(
          block.latex,
          textStyle: tokens.typography.data.copyWith(
            color: tokens.colors.inkPrimary,
          ),
        ),
      ),
      WorkedDirective() => design.WorkedBlock(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final child in block.children)
              _buildBlock(context, child, tokens),
          ],
        ),
      ),
      AsideDirective() => _DirectiveBlock(
        label: 'ASIDE',
        color: tokens.colors.spotIndigo,
        children: block.children,
        view: this,
      ),
      WarnDirective() => _DirectiveBlock(
        label: 'WATCH FOR',
        color: tokens.colors.spotRust,
        children: block.children,
        view: this,
      ),
      LabEmbedBlock() => labBuilder(block.labId),
    };
  }

  Widget _buildHeading(
    BuildContext context,
    HeadingBlock block,
    AtlasTokens tokens,
  ) {
    final text = Text(
      block.spans.whereType<PlainText>().map((s) => s.text).join(),
      style: tokens.typography.displaySection.copyWith(
        color: tokens.colors.inkPrimary,
      ),
    );
    if (block.anchorId == null) return text;
    final key = GlobalKey();
    registerAnchor?.call(block.anchorId!, key);
    return KeyedSubtree(key: key, child: text);
  }

  List<InlineSpan> _inlineSpans(
    BuildContext context,
    List<InlineNode> spans,
    AtlasTokens tokens,
    TextStyle baseStyle,
  ) {
    return [
      for (final node in spans)
        switch (node) {
          PlainText() => TextSpan(text: node.text, style: baseStyle),
          BoldText() => TextSpan(
            text: node.text,
            style: baseStyle.copyWith(fontWeight: FontWeight.w700),
          ),
          ItalicText() => TextSpan(
            text: node.text,
            style: baseStyle.copyWith(fontStyle: FontStyle.italic),
          ),
          CodeSpan() => TextSpan(
            text: node.text,
            style: tokens.typography.code.copyWith(
              color: tokens.colors.inkPrimary,
              backgroundColor: tokens.colors.surfaceInset,
            ),
          ),
          InlineMath() => WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Math.tex(
              node.latex,
              mathStyle: MathStyle.text,
              textStyle: baseStyle,
            ),
          ),
          TermLink() => WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: TermChip(
              label: node.display,
              isResolved: isTermResolved(node.topicId),
              onTap: () => onTermTap(node.topicId),
            ),
          ),
          Citation() => TextSpan(
            text: ' [${node.key}]',
            style: tokens.typography.dataSmall.copyWith(
              color: tokens.colors.spotIndigo,
            ),
          ),
        },
    ];
  }
}

class _DirectiveBlock extends StatelessWidget {
  const _DirectiveBlock({
    required this.label,
    required this.color,
    required this.children,
    required this.view,
  });

  final String label;
  final Color color;
  final List<ContentBlock> children;
  final MarkdownAstView view;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    return Container(
      padding: EdgeInsets.only(left: tokens.spacing.s16),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: color, width: tokens.shape.strokeEmphasis),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: tokens.typography.labelMicro.copyWith(color: color),
          ),
          SizedBox(height: tokens.spacing.s8),
          for (final child in children)
            view._buildBlock(context, child, tokens),
        ],
      ),
    );
  }
}
