import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/material.dart';

/// A tappable numbered callout marker: a 12dp circle with a `label.micro`
/// numeral, expanded to a 44dp hit target (docs/DESIGN_SYSTEM.md §4). Used
/// both as an overlay on the plate diagram and in the callout list below
/// it. The leader line connecting a marker to its diagram feature is
/// diagram-specific geometry drawn by the plate's own painter, not by this
/// widget.
class Callout extends StatelessWidget {
  const Callout({
    required this.number,
    required this.onTap,
    super.key,
    this.active = false,
  });

  final int number;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    final colors = tokens.colors;
    final diameter = tokens.shape.calloutCircleDiameter;
    final hitTarget = tokens.shape.calloutHitTarget;

    return Semantics(
      button: true,
      label: 'Callout $number',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: hitTarget,
          height: hitTarget,
          child: Center(
            child: Container(
              width: diameter,
              height: diameter,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? colors.spotIndigo : colors.surfacePlate,
                border: Border.all(
                  color: active ? colors.spotIndigo : colors.ruleStrong,
                  width: tokens.shape.strokePrimary,
                ),
              ),
              child: Text(
                '$number',
                style: tokens.typography.labelMicro.copyWith(
                  color: active ? colors.surfacePlate : colors.inkPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
