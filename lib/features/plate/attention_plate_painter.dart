import 'package:atlas/design/painters/heatmap.dart';
import 'package:atlas/design/painters/matrix.dart';
import 'package:atlas/design/painters/sequence_strip.dart';
import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:atlas/labs/attention_heatmap/attention_math.dart';
import 'package:flutter/widgets.dart';

/// The plate 25 diagram: the same three toy tokens as t2.md's worked
/// example, carried through query -> key -> score -> mix. Four stages,
/// matching the four callouts in topic.yaml (anchors t2#queries, t2#keys,
/// t2#scores, t2#weighted-sum). The numbers are real — computed by the
/// same `computeAttention` the lab and its tests use, not redrawn by hand.
class AttentionPlatePainter extends CustomPainter {
  AttentionPlatePainter({required this.tokens});

  final AtlasTokens tokens;

  static const List<List<double>> _x = [
    [1.0, 0.0],
    [0.0, 1.0],
    [1.0, 1.0],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final result = computeAttention(
      query: _x,
      key: _x,
      value: _x,
      temperature: 1,
    );

    final stageWidth = size.width / 4;
    const labelHeight = 20.0;
    final stageContentHeight = size.height - labelHeight;

    void stage(int index, String label, void Function(Canvas, Size) draw) {
      canvas
        ..save()
        ..translate(index * stageWidth, 0);
      TextPainter(
          text: TextSpan(text: label, style: tokens.typography.labelMicro),
          textDirection: TextDirection.ltr,
        )
        ..layout(maxWidth: stageWidth)
        ..paint(canvas, const Offset(4, 0));
      canvas.translate(4, labelHeight);
      draw(canvas, Size(stageWidth - 8, stageContentHeight - labelHeight));
      canvas.restore();
    }

    stage(
      0,
      'QUERY',
      (c, s) => MatrixPainter(values: _x, tokens: tokens).paint(c, s),
    );
    stage(
      1,
      'KEY',
      (c, s) => MatrixPainter(values: _x, tokens: tokens).paint(c, s),
    );
    stage(
      2,
      'SCORE',
      (c, s) => HeatmapPainter(
        values: result.weights,
        tokens: tokens,
        decimals: 1,
      ).paint(c, s),
    );
    stage(
      3,
      'MIX',
      (c, s) => SequenceStripPainter(
        labels: const ['x1', 'x2', 'x3'],
        atlasTokens: tokens,
        weights: result.weights[0],
      ).paint(c, Size(s.width, s.height * 0.4)),
    );

    final arrowPaint = Paint()
      ..color = tokens.colors.ruleStrong
      ..strokeWidth = tokens.shape.strokePrimary;
    for (var i = 1; i < 4; i++) {
      final x = stageWidth * i;
      final y = labelHeight + stageContentHeight / 2;
      canvas.drawLine(Offset(x - 6, y), Offset(x + 6, y), arrowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant AttentionPlatePainter oldDelegate) =>
      oldDelegate.tokens != tokens;
}
