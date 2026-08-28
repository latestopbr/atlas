import 'package:atlas/design/primitives/registration_marks.dart';
import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/material.dart';

/// The plate's signature frame: a rectangle (radius 0 — "a plate is a
/// rectangle; that's the point", docs/DESIGN_SYSTEM.md §1), corner
/// registration marks showing which tiers have been read, and a header with
/// the specimen number, family and prerequisite count, above arbitrary
/// content.
class PlateFrame extends StatelessWidget {
  const PlateFrame({
    required this.plateNumber,
    required this.familyLabel,
    required this.prereqLabel,
    required this.tiersRead,
    required this.child,
    super.key,
  }) : assert(tiersRead.length == 4, 'tiersRead must have exactly 4 entries');

  final int plateNumber;
  final String familyLabel;
  final String prereqLabel;

  /// Read state of T1..T4, in order — one per corner.
  final List<bool> tiersRead;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    final colors = tokens.colors;
    final plateNumberLabel = 'PLATE ${plateNumber.toString().padLeft(2, '0')}';

    return Container(
      decoration: BoxDecoration(
        color: colors.surfacePlate,
        border: Border.all(
          color: colors.ruleStrong,
          width: tokens.shape.strokePrimary,
        ),
      ),
      padding: EdgeInsets.all(tokens.spacing.plateFrameInset),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: tokens.spacing.s24),
                child: Column(
                  children: [
                    Text(
                      plateNumberLabel,
                      style: tokens.typography.labelFamily.copyWith(
                        color: colors.inkPrimary,
                      ),
                    ),
                    SizedBox(height: tokens.spacing.s4),
                    Text(
                      '$familyLabel · $prereqLabel',
                      style: tokens.typography.labelMicro.copyWith(
                        color: colors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: tokens.spacing.s16),
              child,
            ],
          ),
          Positioned(
            top: -tokens.spacing.plateFrameInset,
            left: -tokens.spacing.plateFrameInset,
            child: RegistrationMarks(
              corner: PlateCorner.topLeft,
              read: tiersRead[0],
            ),
          ),
          Positioned(
            top: -tokens.spacing.plateFrameInset,
            right: -tokens.spacing.plateFrameInset,
            child: RegistrationMarks(
              corner: PlateCorner.topRight,
              read: tiersRead[1],
            ),
          ),
          Positioned(
            bottom: -tokens.spacing.plateFrameInset,
            left: -tokens.spacing.plateFrameInset,
            child: RegistrationMarks(
              corner: PlateCorner.bottomLeft,
              read: tiersRead[2],
            ),
          ),
          Positioned(
            bottom: -tokens.spacing.plateFrameInset,
            right: -tokens.spacing.plateFrameInset,
            child: RegistrationMarks(
              corner: PlateCorner.bottomRight,
              read: tiersRead[3],
            ),
          ),
        ],
      ),
    );
  }
}
