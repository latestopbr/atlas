import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:atlas/design/tokens/colors.dart';
import 'package:flutter/widgets.dart';

/// A diverging or sequential heatmap — the shared visual for attention
/// weights, deltas, gradients (docs/DESIGN_SYSTEM.md §2). One spot ramp per
/// diagram; never rainbow/viridis/turbo.
class HeatmapPainter extends CustomPainter {
  HeatmapPainter({
    required this.values,
    required this.tokens,
    this.diverging = false,
    this.showValues = true,
    this.decimals = 2,
  }) : assert(values.isNotEmpty, 'values must have at least one row');

  final List<List<double>> values;
  final AtlasTokens tokens;

  /// Use the diverging (signed) ramp instead of the sequential one.
  final bool diverging;
  final bool showValues;
  final int decimals;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = values.length;
    final cols = values.first.length;
    final cellWidth = size.width / cols;
    final cellHeight = size.height / rows;

    final borderPaint = Paint()
      ..color = tokens.colors.ruleHair
      ..style = PaintingStyle.stroke
      ..strokeWidth = tokens.shape.strokeHairline;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final value = values[r][c];
        final color = diverging
            ? AtlasColors.rampDiverging(value)
            : AtlasColors.rampSequential(value);
        final rect = Rect.fromLTWH(
          c * cellWidth,
          r * cellHeight,
          cellWidth,
          cellHeight,
        );
        canvas
          ..drawRect(rect, Paint()..color = color)
          ..drawRect(rect, borderPaint);

        if (showValues) {
          final onColor = _contrastingInk(color);
          final textPainter = TextPainter(
            text: TextSpan(
              text: value.toStringAsFixed(decimals),
              style: tokens.typography.dataSmall.copyWith(color: onColor),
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
    }
  }

  Color _contrastingInk(Color background) =>
      background.computeLuminance() > 0.5
          ? tokens.colors.inkPrimary
          : const Color(0xFFF4F4F4);

  @override
  bool shouldRepaint(covariant HeatmapPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.tokens != tokens ||
      oldDelegate.diverging != diverging ||
      oldDelegate.showValues != showValues;
}
