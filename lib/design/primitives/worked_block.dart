import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/material.dart';

/// Chrome for a `::: worked :::` block — tinted inset, mono figures
/// (docs/CONTENT_SCHEMA.md §3). Takes the rendered content as a child
/// rather than text, since the body may include LaTeX or mixed inline
/// styling composed by the markdown renderer.
class WorkedBlock extends StatelessWidget {
  const WorkedBlock({
    required this.child,
    super.key,
    this.label = 'WORKED EXAMPLE',
  });

  final Widget child;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    final colors = tokens.colors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(tokens.spacing.s16),
      decoration: BoxDecoration(
        color: colors.surfaceInset,
        borderRadius: BorderRadius.circular(tokens.shape.radius6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: tokens.typography.labelMicro.copyWith(
              color: colors.inkSecondary,
            ),
          ),
          SizedBox(height: tokens.spacing.s12),
          DefaultTextStyle.merge(
            style: tokens.typography.data.copyWith(color: colors.inkPrimary),
            child: child,
          ),
        ],
      ),
    );
  }
}
