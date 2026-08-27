import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';

/// Wraps [child] in a themed, sized surface and runs [screenMatchesGolden]
/// for both light and dark, producing `<name>_light` / `<name>_dark`.
Future<void> expectPrimitiveGolden(
  WidgetTester tester,
  String name,
  Widget child, {
  Size size = const Size(360, 160),
}) async {
  for (final entry in {
    'light': const AtlasThemeBuilder().light(),
    'dark': const AtlasThemeBuilder().dark(),
  }.entries) {
    final tokens = entry.value.extension<AtlasTokens>()!;
    await tester.pumpWidgetBuilder(
      Container(
        color: tokens.colors.surfacePage,
        padding: EdgeInsets.all(tokens.spacing.s16),
        child: child,
      ),
      wrapper: (widget) => MaterialApp(theme: entry.value, home: widget),
      surfaceSize: size,
    );
    await screenMatchesGolden(tester, '${name}_${entry.key}');
  }
}
