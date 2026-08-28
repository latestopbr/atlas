import 'dart:math' as math;

import 'package:atlas/design/painters/heatmap.dart';
import 'package:atlas/design/painters/sequence_strip.dart';
import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:atlas/labs/attention_heatmap/attention_lab_state.dart';
import 'package:atlas/labs/attention_heatmap/attention_math.dart';
import 'package:atlas/labs/concept_lab.dart';
import 'package:flutter/material.dart';

/// A short fixed sentence, editable Q/K, temperature on the softmax — the
/// full n x n attention matrix as a diverging... actually sequential
/// (unsigned, [0,1]) heatmap, since post-softmax weights have no negative
/// values. docs/INTERACTIVES.md §3, lab 25.
///
/// The toy Q/K/V vectors below are illustrative, chosen so the default
/// preset shows a legible pattern by hand — not trained embeddings, and
/// the content (t2.md, t3.md) says so.
class AttentionHeatmapLab implements ConceptLab {
  const AttentionHeatmapLab();

  static const List<String> _tokens = ['Cat', 'chased', 'mouse', 'it'];

  // K: roughly one-hot per token, with "it" leaning toward "mouse" (its
  // usual referent) so the default preset shows a real coreference-shaped
  // pattern.
  static const List<List<double>> _baseKey = [
    [1.0, 0.0, 0.0],
    [0.0, 1.0, 0.0],
    [0.0, 0.0, 1.0],
    [0.2, 0.0, 0.8],
  ];

  static const List<List<double>> _baseQuery = [
    [0.2, 0.8, 0.0], // Cat -> mostly attends to "chased"
    [0.5, 0.0, 0.5], // chased -> attends to both Cat and mouse
    [0.0, 0.8, 0.2], // mouse -> mostly attends to "chased"
    [0.1, 0.0, 0.9], // it -> mostly attends to "mouse", by default
  ];

  static const List<List<double>> _baseValue = [
    [1.0, 0.0, 0.0],
    [0.0, 1.0, 0.0],
    [0.0, 0.0, 1.0],
    [0.0, 0.0, 1.0],
  ];

  static const double _queryComponentBound = 5;

  AttentionLabState _defaultState() => const AttentionLabState(
    tokens: _tokens,
    baseQuery: _baseQuery,
    baseKey: _baseKey,
    baseValue: _baseValue,
    queryOverrides: {},
    keyOverrides: {},
    temperature: 1,
    selectedToken: 3,
    activePresetId: 'default',
  );

  @override
  String get id => 'attention-heatmap';

  @override
  String get title => 'Attention Heatmap';

  @override
  String get whatToNotice =>
      'Every row of the heatmap sums to 1 — attention is always a weighted '
      'average, never a selection. Edit a query and the whole row it '
      'belongs to reshapes.';

  @override
  List<LabPreset> get presets => [
    LabPreset(id: 'default', label: 'Default', build: _defaultState),
    LabPreset(
      id: 'high-temperature',
      label: 'Too hot (degenerate)',
      build: () => _defaultState().copyWith(
        temperature: 12,
        activePresetId: 'high-temperature',
      ),
    ),
    LabPreset(
      id: 'low-temperature',
      label: 'Too cold (collapsed)',
      build: () => _defaultState().copyWith(
        temperature: 0.05,
        activePresetId: 'low-temperature',
      ),
    ),
  ];

  @override
  LabChallenge get challenge => LabChallenge(
    description:
        'Make token 4 ("it") attend almost entirely to token 1 ("Cat") '
        'by editing its query.',
    isSatisfied: (state) {
      final s = state as AttentionLabState;
      final result = computeAttention(
        query: List.generate(s.sequenceLength, s.effectiveQuery),
        key: List.generate(s.sequenceLength, s.effectiveKey),
        value: s.baseValue,
        temperature: s.temperature,
      );
      return result.weights[3][0] > 0.7;
    },
  );

  AttentionResult _resultFor(AttentionLabState state) => computeAttention(
    query: List.generate(state.sequenceLength, state.effectiveQuery),
    key: List.generate(state.sequenceLength, state.effectiveKey),
    value: state.baseValue,
    temperature: state.temperature,
  );

  @override
  Widget controls(
    BuildContext context,
    LabState state,
    ValueChanged<LabState> onChanged,
  ) {
    final s = state as AttentionLabState;
    final tokens = AtlasTokens.light; // token editing UI is theme-neutral text
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('EDIT QUERY FOR', style: tokens.typography.labelMicro),
        Wrap(
          spacing: 8,
          children: [
            for (var i = 0; i < s.tokens.length; i++)
              ChoiceChip(
                label: Text('${i + 1}. ${s.tokens[i]}'),
                selected: s.selectedToken == i,
                onSelected: (_) => onChanged(s.copyWith(selectedToken: i)),
              ),
          ],
        ),
        for (var d = 0; d < s.dimension; d++)
          _QuerySlider(
            label: 'q[${s.selectedToken}][$d]',
            value: s.effectiveQuery(s.selectedToken)[d],
            min: -_queryComponentBound,
            max: _queryComponentBound,
            onChanged: (v) {
              final current = List<double>.from(
                s.effectiveQuery(s.selectedToken),
              );
              current[d] = v;
              onChanged(
                s.copyWith(
                  queryOverrides: {
                    ...s.queryOverrides,
                    s.selectedToken: current,
                  },
                ),
              );
            },
          ),
        Text('TEMPERATURE', style: tokens.typography.labelMicro),
        Slider(
          value: s.temperature.clamp(0.05, 12),
          min: 0.05,
          max: 12,
          onChanged: (v) => onChanged(s.copyWith(temperature: v)),
        ),
      ],
    );
  }

  @override
  void paint(Canvas canvas, Size size, LabState state, AtlasTokens tokens) {
    final s = state as AttentionLabState;
    final result = _resultFor(s);
    final stripHeight = size.height * 0.16;
    final heatmapSize = Size(size.width, size.height - stripHeight * 2);

    SequenceStripPainter(
      labels: s.tokens,
      atlasTokens: tokens,
      highlightIndex: s.selectedToken,
    ).paint(canvas, Size(size.width, stripHeight));

    canvas
      ..save()
      ..translate(0, stripHeight);
    HeatmapPainter(
      values: result.weights,
      tokens: tokens,
    ).paint(canvas, heatmapSize);
    canvas
      ..restore()
      ..save()
      ..translate(0, stripHeight + heatmapSize.height);
    SequenceStripPainter(
      labels: s.tokens,
      atlasTokens: tokens,
      weights: result.weights[s.selectedToken],
    ).paint(canvas, Size(size.width, stripHeight));
    canvas.restore();
  }

  @override
  void paintStaticFrame(Canvas canvas, Size size, AtlasTokens tokens) {
    // Parameter-driven, not time-driven: the default state already is the
    // static frame.
    paint(canvas, size, _defaultState(), tokens);
  }

  @override
  List<LabReadout> readouts(LabState state) {
    final s = state as AttentionLabState;
    final result = _resultFor(s);
    final row = result.weights[s.selectedToken];
    var topIndex = 0;
    for (var i = 1; i < row.length; i++) {
      if (row[i] > row[topIndex]) topIndex = i;
    }
    final entropy = -row
        .where((w) => w > 0)
        .map((w) => w * _log2(w))
        .fold<double>(0, (a, b) => a + b);
    return [
      LabReadout(
        label: 'top attended',
        value: s.tokens[topIndex],
        unit: '${(row[topIndex] * 100).toStringAsFixed(1)}%',
      ),
      LabReadout(
        label: 'row entropy',
        value: entropy.toStringAsFixed(3),
        unit: 'bits',
      ),
      LabReadout(
        label: 'temperature',
        value: s.temperature.toStringAsFixed(2),
      ),
    ];
  }
}

double _log2(double x) => x <= 0 ? 0 : math.log(x) / math.ln2;

class _QuerySlider extends StatelessWidget {
  const _QuerySlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = AtlasTokens.light;
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(
            '$label ${value.toStringAsFixed(2)}',
            style: tokens.typography.dataSmall,
          ),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
