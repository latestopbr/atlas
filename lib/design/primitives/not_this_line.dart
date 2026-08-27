import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/material.dart';

/// The `not_this` line — one sentence separating a topic from its nearest
/// confusable neighbour (docs/CONTENT_STYLE_GUIDE.md §3).
class NotThisLine extends StatelessWidget {
  const NotThisLine({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    final colors = tokens.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'NOT THIS  ',
          style: tokens.typography.labelMicro.copyWith(
            color: colors.inkTertiary,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: tokens.typography.bodySmall.copyWith(
              color: colors.inkSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
