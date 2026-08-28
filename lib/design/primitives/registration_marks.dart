import 'package:atlas/design/theme/atlas_theme.dart';
import 'package:flutter/material.dart';

/// Which corner of the plate frame this mark sits at — each corner stands
/// for one of the four depth tiers.
enum PlateCorner { topLeft, topRight, bottomLeft, bottomRight }

/// One corner registration mark: an L-shaped crop-mark bracket, filled with
/// a small tick when that tier has been read. Four of these, one per
/// [PlateCorner], form the frame's tier-read indicator
/// (docs/DESIGN_SYSTEM.md §1).
class RegistrationMarks extends StatelessWidget {
  const RegistrationMarks({
    required this.corner,
    required this.read,
    super.key,
    this.size = 20,
  });

  final PlateCorner corner;
  final bool read;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AtlasTokens>()!;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RegistrationMarkPainter(
          corner: corner,
          read: read,
          strokeColor: tokens.colors.ruleStrong,
          fillColor: tokens.colors.spotIndigo,
          strokeWidth: tokens.shape.strokeEmphasis,
        ),
      ),
    );
  }
}

class _RegistrationMarkPainter extends CustomPainter {
  _RegistrationMarkPainter({
    required this.corner,
    required this.read,
    required this.strokeColor,
    required this.fillColor,
    required this.strokeWidth,
  });

  final PlateCorner corner;
  final bool read;
  final Color strokeColor;
  final Color fillColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final armLength = size.shortestSide * 0.6;
    final linePaint = Paint()
      ..color = strokeColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    final Offset vertex;
    final Offset horizontalEnd;
    final Offset verticalEnd;
    switch (corner) {
      case PlateCorner.topLeft:
        vertex = Offset.zero;
        horizontalEnd = Offset(armLength, 0);
        verticalEnd = Offset(0, armLength);
      case PlateCorner.topRight:
        vertex = Offset(size.width, 0);
        horizontalEnd = Offset(size.width - armLength, 0);
        verticalEnd = Offset(size.width, armLength);
      case PlateCorner.bottomLeft:
        vertex = Offset(0, size.height);
        horizontalEnd = Offset(armLength, size.height);
        verticalEnd = Offset(0, size.height - armLength);
      case PlateCorner.bottomRight:
        vertex = Offset(size.width, size.height);
        horizontalEnd = Offset(size.width - armLength, size.height);
        verticalEnd = Offset(size.width, size.height - armLength);
    }

    canvas
      ..drawLine(vertex, horizontalEnd, linePaint)
      ..drawLine(vertex, verticalEnd, linePaint);

    if (read) {
      final fillPaint = Paint()..color = fillColor;
      canvas.drawCircle(vertex, strokeWidth * 1.6, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RegistrationMarkPainter oldDelegate) =>
      oldDelegate.corner != corner ||
      oldDelegate.read != read ||
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
