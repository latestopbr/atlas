import 'package:atlas/design/tokens/colors.dart';
import 'package:atlas/design/tokens/motion.dart';
import 'package:atlas/design/tokens/shape.dart';
import 'package:atlas/design/tokens/spacing.dart';
import 'package:atlas/design/tokens/typography.dart';
import 'package:flutter/material.dart';

/// The single source of colour, type, spacing, motion and shape for the
/// whole app. Looked up via `Theme.of(context).extension<AtlasTokens>()!`.
/// No raw hex, `TextStyle`, or magic spacing number is permitted outside
/// `lib/design/` — everything comes from here.
///
/// The field is named `typography`, not `type`: [ThemeExtension] itself
/// declares `Object get type => T`, used internally for extension lookup,
/// and a field called `type` would shadow it.
class AtlasTokens extends ThemeExtension<AtlasTokens> {
  const AtlasTokens({
    required this.colors,
    required this.typography,
    required this.spacing,
    required this.motion,
    required this.shape,
  });

  static final AtlasTokens light = AtlasTokens(
    colors: AtlasColors.light(),
    typography: AtlasType.standard(),
    spacing: const AtlasSpacing(),
    motion: const AtlasMotion(),
    shape: const AtlasShape(),
  );

  static final AtlasTokens dark = AtlasTokens(
    colors: AtlasColors.dark(),
    typography: AtlasType.standard(),
    spacing: const AtlasSpacing(),
    motion: const AtlasMotion(),
    shape: const AtlasShape(),
  );

  final AtlasColors colors;
  final AtlasType typography;
  final AtlasSpacing spacing;
  final AtlasMotion motion;
  final AtlasShape shape;

  @override
  AtlasTokens copyWith({
    AtlasColors? colors,
    AtlasType? typography,
    AtlasSpacing? spacing,
    AtlasMotion? motion,
    AtlasShape? shape,
  }) =>
      AtlasTokens(
        colors: colors ?? this.colors,
        typography: typography ?? this.typography,
        spacing: spacing ?? this.spacing,
        motion: motion ?? this.motion,
        shape: shape ?? this.shape,
      );

  @override
  AtlasTokens lerp(ThemeExtension<AtlasTokens>? other, double t) {
    if (other is! AtlasTokens) return this;
    return AtlasTokens(
      colors: colors.lerp(other.colors, t),
      typography: typography.lerp(other.typography, t),
      // Spacing, motion and shape don't vary between light and dark.
      spacing: spacing,
      motion: motion,
      shape: shape,
    );
  }
}

/// Builds the light and dark [ThemeData] for the app, each carrying an
/// [AtlasTokens] extension.
class AtlasThemeBuilder {
  const AtlasThemeBuilder();

  ThemeData light() => _build(AtlasTokens.light, Brightness.light);

  ThemeData dark() => _build(AtlasTokens.dark, Brightness.dark);

  ThemeData _build(AtlasTokens tokens, Brightness brightness) {
    final colors = tokens.colors;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.spotIndigo,
      onPrimary: colors.surfacePlate,
      secondary: colors.spotRust,
      onSecondary: colors.surfacePlate,
      error: colors.spotRust,
      onError: colors.surfacePlate,
      surface: colors.surfacePlate,
      onSurface: colors.inkPrimary,
    );
    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.surfacePage,
      canvasColor: colors.surfacePage,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: TextTheme(
        headlineLarge: tokens.typography.displayPlate.copyWith(
          color: colors.inkPrimary,
        ),
        headlineMedium: tokens.typography.displaySection.copyWith(
          color: colors.inkPrimary,
        ),
        bodyLarge: tokens.typography.bodyLead.copyWith(
          color: colors.inkPrimary,
        ),
        bodyMedium: tokens.typography.body.copyWith(color: colors.inkPrimary),
        bodySmall: tokens.typography.bodySmall.copyWith(
          color: colors.inkSecondary,
        ),
      ),
      extensions: [tokens],
    );
  }
}
