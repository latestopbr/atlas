import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:atlas/design/tokens/colors.dart';
import 'package:flutter/material.dart';

/// Segmented tier switch — `[ FIELD NOTE ][ ANATOMY ][ MEAS ][ WILD ]`
/// (docs/SPEC.md §6.1). Takes plain labels rather than the domain `Tier`
/// enum so `lib/design` stays free of domain imports.
class TierSelector extends StatelessWidget {
  const TierSelector({
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    super.key,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    final colors = tokens.colors;

    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: _Segment(
              label: labels[i],
              selected: i == selectedIndex,
              onTap: () => onChanged(i),
              tokens: tokens,
              colors: colors,
            ),
          ),
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.tokens,
    required this.colors,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final AtlasTokens tokens;
  final AtlasColors colors;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: BoxConstraints(minHeight: tokens.shape.minTouchTarget),
          padding: EdgeInsets.symmetric(vertical: tokens.spacing.s8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? colors.spotIndigo : colors.ruleHair,
                width: selected
                    ? tokens.shape.strokeEmphasis
                    : tokens.shape.strokeHairline,
              ),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            style: tokens.typography.labelFamily.copyWith(
              color: selected ? colors.spotIndigo : colors.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
