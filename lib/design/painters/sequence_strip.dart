import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:atlas/design/tokens/colors.dart';
import 'package:flutter/widgets.dart';

/// A horizontal strip of tokens, each cell optionally tinted by a weight
/// (the sequential ramp) — used to show per-token mixing weights, KV cache
/// growth, and similar sequence-indexed quantities.
class SequenceStripPainter extends CustomPainter {
  SequenceStripPainter({
    required this.labels,
    required this.atlasTokens,
    this.weights,
    this.highlightIndex,
  }) : assert(
          weights == null || weights.length == labels.length,
          'weights must be null or match labels length',
        );

  /// Token strings, in sequence order.
  final List<String> labels;
  final AtlasTokens atlasTokens;

  /// Optional per-token weight in [0, 1], shown as sequential-ramp fill.
  final List<double>? weights;
  final int? highlightIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final count = labels.length;
    final cellWidth = size.width / count;

    final borderPaint = Paint()
      ..color = atlasTokens.colors.ruleStrong
      ..style = PaintingStyle.stroke
      ..strokeWidth = atlasTokens.shape.strokeHairline;

    for (var i = 0; i < count; i++) {
      final rect = Rect.fromLTWH(i * cellWidth, 0, cellWidth, size.height);
      final fill = weights != null
          ? AtlasColors.rampSequential(weights![i])
          : atlasTokens.colors.surfacePlate;
      canvas.drawRect(rect, Paint()..color = fill);
      if (i == highlightIndex) {
        canvas.drawRect(
          rect.deflate(atlasTokens.shape.strokeEmphasis),
          Paint()
            ..color = atlasTokens.colors.spotIndigo
            ..style = PaintingStyle.stroke
            ..strokeWidth = atlasTokens.shape.strokeEmphasis,
        );
      }
      canvas.drawRect(rect, borderPaint);

      final onColor = weights != null && weights![i] > 0.5
          ? const Color(0xFFF4F4F4)
          : atlasTokens.colors.inkPrimary;
      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: atlasTokens.typography.dataSmall.copyWith(color: onColor),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: cellWidth);
      textPainter.paint(
        canvas,
        Offset(
          rect.center.dx - textPainter.width / 2,
          rect.center.dy - textPainter.height / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant SequenceStripPainter oldDelegate) =>
      oldDelegate.labels != labels ||
      oldDelegate.weights != weights ||
      oldDelegate.highlightIndex != highlightIndex ||
      oldDelegate.atlasTokens != atlasTokens;
}
