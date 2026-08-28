import 'package:flutter/animation.dart';

/// Motion tokens from docs/DESIGN_SYSTEM.md §5.
class AtlasMotion {
  const AtlasMotion();

  Duration get micro => const Duration(milliseconds: 120);
  Duration get standard => const Duration(milliseconds: 200);
  Duration get enter => const Duration(milliseconds: 320);
  Duration get sequenceStagger => const Duration(milliseconds: 40);

  /// The one orchestrated moment (the plate open) must complete within this
  /// total, interruptible by any touch.
  Duration get plateOpenBudget => const Duration(milliseconds: 520);

  Curve get curve => Curves.easeOutCubic;
}
