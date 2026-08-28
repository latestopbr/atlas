import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/material.dart';

/// One misconception, rendered `claim -> why it's tempting -> what's true`
/// (docs/CONTENT_STYLE_GUIDE.md §3), with a rust accent rule marking it as
/// a correction.
class MisconceptionBlock extends StatelessWidget {
  const MisconceptionBlock({
    required this.claim,
    required this.tempting,
    required this.truth,
    super.key,
  });

  final String claim;
  final String tempting;
  final String truth;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    final colors = tokens.colors;

    return Container(
      padding: EdgeInsets.only(left: tokens.spacing.s16),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: colors.spotRust,
            width: tokens.shape.strokeEmphasis,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            claim,
            style: tokens.typography.body.copyWith(color: colors.inkPrimary),
          ),
          SizedBox(height: tokens.spacing.s12),
          Text(
            'TEMPTING BECAUSE',
            style: tokens.typography.labelMicro.copyWith(
              color: colors.inkTertiary,
            ),
          ),
          SizedBox(height: tokens.spacing.s4),
          Text(
            tempting,
            style: tokens.typography.bodySmall.copyWith(
              color: colors.inkSecondary,
            ),
          ),
          SizedBox(height: tokens.spacing.s12),
          Text(
            'WHAT’S TRUE',
            style: tokens.typography.labelMicro.copyWith(
              color: colors.spotRust,
            ),
          ),
          SizedBox(height: tokens.spacing.s4),
          Text(
            truth,
            style: tokens.typography.bodySmall.copyWith(
              color: colors.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
