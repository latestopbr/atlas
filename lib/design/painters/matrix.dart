import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/widgets.dart';

/// A matrix drawn as a real grid — cell borders, `data.small` mono figures,
/// never an abstract blob (docs/DESIGN_SYSTEM.md §4).
class MatrixPainter extends CustomPainter {
  MatrixPainter({
    required this.values,
    required this.tokens,
    this.decimals = 2,
    this.highlightRow,
    this.highlightCol,
  }) : assert(values.isNotEmpty, 'values must have at least one row');

  final List<List<double>> values;
  final AtlasTokens tokens;
  final int decimals;
  final int? highlightRow;
  final int? highlightCol;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = values.length;
    final cols = values.first.length;
    final cellWidth = size.width / cols;
    final cellHeight = size.height / rows;

    final borderPaint = Paint()
      ..color = tokens.colors.ruleStrong
      ..style = PaintingStyle.stroke
      ..strokeWidth = tokens.shape.strokeHairline;

    final highlightPaint = Paint()..color = tokens.colors.spotIndigoWash;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final rect = Rect.fromLTWH(
          c * cellWidth,
          r * cellHeight,
          cellWidth,
          cellHeight,
        );
        if (r == highlightRow || c == highlightCol) {
          canvas.drawRect(rect, highlightPaint);
        }
        canvas.drawRect(rect, borderPaint);

        final textPainter = TextPainter(
          text: TextSpan(
            text: values[r][c].toStringAsFixed(decimals),
            style: tokens.typography.dataSmall.copyWith(
              color: tokens.colors.inkPrimary,
            ),
          ),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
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

  @override
  bool shouldRepaint(covariant MatrixPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.tokens != tokens ||
      oldDelegate.highlightRow != highlightRow ||
      oldDelegate.highlightCol != highlightCol;
}
