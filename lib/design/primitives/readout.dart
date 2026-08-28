import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/material.dart';

/// A single live numeric value — label above, value (and optional unit)
/// below in tabular-figure mono. Used for lab readouts.
class Readout extends StatelessWidget {
  const Readout({
    required this.label,
    required this.value,
    super.key,
    this.unit,
  });

  final String label;
  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: tokens.typography.labelMicro.copyWith(
            color: tokens.colors.inkSecondary,
          ),
        ),
        SizedBox(height: tokens.spacing.s4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: tokens.typography.data.copyWith(
                color: tokens.colors.inkPrimary,
              ),
            ),
            if (unit != null) ...[
              SizedBox(width: tokens.spacing.s4),
              Text(
                unit!,
                style: tokens.typography.dataSmall.copyWith(
                  color: tokens.colors.inkTertiary,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
