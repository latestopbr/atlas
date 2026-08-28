import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/material.dart';

/// Inline chip for a `[[term]]` reference. When [isResolved] is false the
/// target topic has no content yet (only permitted during the Batch 3
/// exception window, docs/TOPICS.md "Build order") and the chip renders
/// muted and non-interactive — tapping does nothing, [onTap] is never
/// called.
class TermChip extends StatelessWidget {
  const TermChip({
    required this.label,
    required this.isResolved,
    super.key,
    this.onTap,
  });

  final String label;
  final bool isResolved;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    final colors = tokens.colors;
    final background = isResolved ? colors.spotIndigoWash : colors.surfaceInset;
    final foreground = isResolved ? colors.spotIndigo : colors.inkTertiary;

    return Semantics(
      button: isResolved,
      label: isResolved ? label : '$label — not yet in this atlas',
      child: GestureDetector(
        onTap: isResolved ? onTap : null,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.s8,
            vertical: tokens.spacing.s4,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(tokens.shape.radius2),
            border: isResolved
                ? null
                : Border.all(
                    color: colors.ruleHair,
                    width: tokens.shape.strokeHairline,
                  ),
          ),
          child: Text(
            label,
            style: tokens.typography.body.copyWith(
              color: foreground,
              fontStyle: isResolved ? FontStyle.normal : FontStyle.italic,
            ),
          ),
        ),
      ),
    );
  }
}
