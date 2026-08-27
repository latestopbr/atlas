import 'package:flutter/painting.dart';

/// Colour tokens from docs/DESIGN_SYSTEM.md §2. Two-spot-printing model:
/// paper, ink, and two spot colours (indigo, rust) plus a verified-state
/// spot (moss). The diverging/sequential data ramps are identical in light
/// and dark per the design doc ("both modes, values in light mode").
class AtlasColors {
  const AtlasColors({
    required this.surfacePage,
    required this.surfacePlate,
    required this.surfaceInset,
    required this.ruleHair,
    required this.ruleStrong,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.spotIndigo,
    required this.spotIndigoWash,
    required this.spotRust,
    required this.spotRustWash,
    required this.spotMoss,
  });

  factory AtlasColors.light() => const AtlasColors(
        surfacePage: Color(0xFFDEE2D9),
        surfacePlate: Color(0xFFEDEFE9),
        surfaceInset: Color(0xFFD3D8CE),
        ruleHair: Color(0xFFB6BDB2),
        ruleStrong: Color(0xFF8D958A),
        inkPrimary: Color(0xFF171C1F),
        inkSecondary: Color(0xFF4A5358),
        inkTertiary: Color(0xFF78827F),
        spotIndigo: Color(0xFF2F3D8C),
        spotIndigoWash: Color(0xFFC9CEE4),
        spotRust: Color(0xFFA8442A),
        spotRustWash: Color(0xFFE6CBC1),
        spotMoss: Color(0xFF4E6B3E),
      );

  factory AtlasColors.dark() => const AtlasColors(
        surfacePage: Color(0xFF141A1C),
        surfacePlate: Color(0xFF1C2325),
        surfaceInset: Color(0xFF101517),
        ruleHair: Color(0xFF2C3437),
        ruleStrong: Color(0xFF454F52),
        inkPrimary: Color(0xFFDDE2DA),
        inkSecondary: Color(0xFF9AA49E),
        inkTertiary: Color(0xFF6B7570),
        spotIndigo: Color(0xFF8A97E0),
        spotIndigoWash: Color(0xFF232A45),
        spotRust: Color(0xFFE0805F),
        spotRustWash: Color(0xFF3A2620),
        spotMoss: Color(0xFF8FBE72),
      );

  final Color surfacePage;
  final Color surfacePlate;
  final Color surfaceInset;
  final Color ruleHair;
  final Color ruleStrong;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkTertiary;
  final Color spotIndigo;
  final Color spotIndigoWash;
  final Color spotRust;
  final Color spotRustWash;
  final Color spotMoss;

  /// The seven anchor stops of the diverging data ramp, indigo -> paper ->
  /// rust, at t = -1, -0.66, -0.33, 0, 0.33, 0.66, 1.
  static const _divergingStops = <Color>[
    Color(0xFF2F3D8C),
    Color(0xFF6470B0),
    Color(0xFFA3ABCE),
    Color(0xFFDEE2D9),
    Color(0xFFD0A392),
    Color(0xFFBC6A4C),
    Color(0xFFA8442A),
  ];
  static const _divergingPositions = <double>[
    -1,
    -0.66,
    -0.33,
    0,
    0.33,
    0.66,
    1,
  ];

  /// Diverging ramp for signed values (attention deltas, weights, gradients)
  /// with a meaningful zero. [t] is clamped to [-1, 1].
  static Color rampDiverging(double t) {
    final clamped = t.clamp(-1.0, 1.0);
    for (var i = 0; i < _divergingPositions.length - 1; i++) {
      final start = _divergingPositions[i];
      final end = _divergingPositions[i + 1];
      if (clamped >= start && clamped <= end) {
        final localT = (clamped - start) / (end - start);
        return Color.lerp(
          _divergingStops[i],
          _divergingStops[i + 1],
          localT,
        )!;
      }
    }
    return _divergingStops.last;
  }

  /// Sequential ramp for unsigned magnitudes (probabilities, attention
  /// weights) — the indigo half of the diverging ramp only. [t] is clamped
  /// to [0, 1].
  static Color rampSequential(double t) {
    final clamped = t.clamp(0.0, 1.0);
    return Color.lerp(
      const Color(0xFFDEE2D9),
      const Color(0xFF2F3D8C),
      clamped,
    )!;
  }

  AtlasColors lerp(AtlasColors other, double t) => AtlasColors(
        surfacePage: Color.lerp(surfacePage, other.surfacePage, t)!,
        surfacePlate: Color.lerp(surfacePlate, other.surfacePlate, t)!,
        surfaceInset: Color.lerp(surfaceInset, other.surfaceInset, t)!,
        ruleHair: Color.lerp(ruleHair, other.ruleHair, t)!,
        ruleStrong: Color.lerp(ruleStrong, other.ruleStrong, t)!,
        inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
        inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
        inkTertiary: Color.lerp(inkTertiary, other.inkTertiary, t)!,
        spotIndigo: Color.lerp(spotIndigo, other.spotIndigo, t)!,
        spotIndigoWash: Color.lerp(spotIndigoWash, other.spotIndigoWash, t)!,
        spotRust: Color.lerp(spotRust, other.spotRust, t)!,
        spotRustWash: Color.lerp(spotRustWash, other.spotRustWash, t)!,
        spotMoss: Color.lerp(spotMoss, other.spotMoss, t)!,
      );
}
