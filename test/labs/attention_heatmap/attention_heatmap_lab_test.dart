import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:atlas/labs/attention_heatmap/attention_heatmap_lab.dart';
import 'package:atlas/labs/attention_heatmap/attention_lab_state.dart';
import 'package:atlas/labs/concept_lab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';

class _LabPainter extends CustomPainter {
  _LabPainter(this.lab, this.state, this.tokens, {this.static = false});
  final ConceptLab lab;
  final LabState state;
  final AtlasTokens tokens;
  final bool static;

  @override
  void paint(Canvas canvas, Size size) {
    if (static) {
      lab.paintStaticFrame(canvas, size, tokens);
    } else {
      lab.paint(canvas, size, state, tokens);
    }
  }

  @override
  bool shouldRepaint(covariant _LabPainter oldDelegate) => true;
}

void main() {
  const lab = AttentionHeatmapLab();

  test('id and title are set', () {
    expect(lab.id, 'attention-heatmap');
    expect(lab.title, isNotEmpty);
  });

  test('ships at least 3 presets, including a degenerate one', () {
    expect(lab.presets.length, greaterThanOrEqualTo(3));
    expect(lab.presets.map((p) => p.id), contains('high-temperature'));
  });

  test('the challenge predicate goes false -> true as the query is edited', () {
    final defaultState =
        lab.presets.firstWhere((p) => p.id == 'default').build()
            as AttentionLabState;
    expect(lab.challenge.isSatisfied(defaultState), isFalse);

    final edited = defaultState.copyWith(
      queryOverrides: {
        3: [5.0, 0.0, 0.0],
      },
    );
    expect(lab.challenge.isSatisfied(edited), isTrue);
  });

  test('readouts report the top-attended token and its weight', () {
    final defaultState =
        lab.presets.firstWhere((p) => p.id == 'default').build()
            as AttentionLabState;
    final readouts = lab.readouts(defaultState);
    expect(readouts, isNotEmpty);
    final topAttended = readouts.firstWhere((r) => r.label == 'top attended');
    // By construction, "it" (index 3) attends most to "mouse" by default.
    expect(topAttended.value, 'mouse');
  });

  testGoldens('AttentionHeatmapLab initial frame', (tester) async {
    final defaultState = lab.presets
        .firstWhere((p) => p.id == 'default')
        .build();
    for (final entry in {
      'light': AtlasTokens.light,
      'dark': AtlasTokens.dark,
    }.entries) {
      await tester.pumpWidgetBuilder(
        SizedBox(
          width: 360,
          height: 280,
          child: CustomPaint(
            painter: _LabPainter(lab, defaultState, entry.value),
          ),
        ),
        wrapper: (child) => MaterialApp(home: Material(child: child)),
        surfaceSize: const Size(360, 280),
      );
      await screenMatchesGolden(
        tester,
        'attention_heatmap_initial_${entry.key}',
      );
    }
  });

  testGoldens('AttentionHeatmapLab static frame renders without state', (
    tester,
  ) async {
    await tester.pumpWidgetBuilder(
      SizedBox(
        width: 360,
        height: 280,
        child: CustomPaint(
          painter: _LabPainter(
            lab,
            lab.presets.first.build(),
            AtlasTokens.light,
            static: true,
          ),
        ),
      ),
      wrapper: (child) => MaterialApp(home: Material(child: child)),
      surfaceSize: const Size(360, 280),
    );
    await screenMatchesGolden(tester, 'attention_heatmap_static');
  });
}
