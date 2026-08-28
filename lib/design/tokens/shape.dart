/// Shape tokens from docs/DESIGN_SYSTEM.md §4. Radii: 0 for plate frames and
/// diagram elements, 2 for chips and inputs, 6 for sheets and cards. Nothing
/// is a pill.
class AtlasShape {
  const AtlasShape();

  double get radius0 => 0;
  double get radius2 => 2;
  double get radius6 => 6;

  /// Hairline / grid stroke weight.
  double get strokeHairline => 0.75;

  /// Primary structure stroke weight.
  double get strokePrimary => 1.5;

  /// Emphasis / active stroke weight.
  double get strokeEmphasis => 2.5;

  /// Minimum touch target.
  double get minTouchTarget => 48;

  /// Callout hit-target — expanded beyond the drawn 12dp circle.
  double get calloutHitTarget => 44;

  /// Drawn diameter of a callout number circle.
  double get calloutCircleDiameter => 12;

  /// Leader line terminal tick length.
  double get calloutLeaderTick => 8;
}
