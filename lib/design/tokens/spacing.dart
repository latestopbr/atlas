/// Spacing scale from docs/DESIGN_SYSTEM.md §4. Base unit 4; these eight
/// values are the *only* spacing allowed anywhere in `lib/features/` or
/// `lib/labs/`. `screenHorizontal` (20) is the one documented exception to
/// the scale.
class AtlasSpacing {
  const AtlasSpacing();

  double get s4 => 4;
  double get s8 => 8;
  double get s12 => 12;
  double get s16 => 16;
  double get s24 => 24;
  double get s32 => 32;
  double get s48 => 48;
  double get s64 => 64;

  /// Screen horizontal padding — the one documented exception to the scale.
  double get screenHorizontal => 20;

  /// Plate frame inset.
  double get plateFrameInset => 16;
}
