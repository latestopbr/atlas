import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/widgets.dart';

/// Background reference grid — hairline rules only, the backdrop other
/// painters in this directory draw on top of (docs/DESIGN_SYSTEM.md §4).
class GridPainter extends CustomPainter {
  GridPainter({required this.columns, required this.rows, required this.tokens})
      : assert(columns > 0 && rows > 0, 'columns and rows must be positive');

  final int columns;
  final int rows;
  final AtlasTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = tokens.colors.ruleHair
      ..strokeWidth = tokens.shape.strokeHairline;

    final cellWidth = size.width / columns;
    final cellHeight = size.height / rows;

    for (var c = 0; c <= columns; c++) {
      final x = c * cellWidth;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var r = 0; r <= rows; r++) {
      final y = r * cellHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) =>
      oldDelegate.columns != columns ||
      oldDelegate.rows != rows ||
      oldDelegate.tokens != tokens;
}
