import 'package:flutter/material.dart';

import '../domain/loomis_geometry.dart';
import '../domain/loomis_guide.dart';

/// Paints the vector Loomis head construction guide over the reference photo.
class LoomisPainter extends CustomPainter {
  const LoomisPainter({
    required this.guide,
    required this.ghostMode,
    this.guideOpacity = 1.0,
    this.guideStrokeWidth = 1.5,
    this.lineColor = const Color(0xFFFFB74D),
  });

  final LoomisGuide guide;
  final bool ghostMode;
  final double guideOpacity;
  final double guideStrokeWidth;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    final opacity = (ghostMode ? 0.25 : 0.88) * guideOpacity.clamp(0.0, 1.0);
    if (opacity <= 0.001) {
      return;
    }

    final geom = LoomisGeometry.compute(
      centerX: guide.centerX,
      centerY: guide.centerY,
      radius: guide.radius,
      tiltDeg: guide.tiltDeg,
      eyeLineFactor: guide.eyeLineFactor,
      noseLineFactor: guide.noseLineFactor,
      chinLineFactor: guide.chinLineFactor,
      jawWidthFactor: guide.jawWidthFactor,
      canvasWidth: size.width,
      canvasHeight: size.height,
    );

    final strokeWidth = guideStrokeWidth.clamp(1.0, 5.0);

    final primaryPaint = Paint()
      ..color = lineColor.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final secondaryPaint = Paint()
      ..color = lineColor.withValues(alpha: opacity * 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (strokeWidth * 0.72).clamp(0.8, 4.0)
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: opacity * 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 1.8
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final center = Offset(geom.center.x, geom.center.y);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(geom.tiltRad);
    canvas.translate(-center.dx, -center.dy);

    void drawLineWithHalo(LoomisSegment segment, Paint paint) {
      final p1 = Offset(segment.start.x, segment.start.y);
      final p2 = Offset(segment.end.x, segment.end.y);
      canvas.drawLine(p1, p2, shadowPaint);
      canvas.drawLine(p1, p2, paint);
    }

    // 1. Cranial sphere
    canvas.drawCircle(center, geom.radiusPx, shadowPaint);
    canvas.drawCircle(center, geom.radiusPx, primaryPaint);

    // 2. Vertical center line
    drawLineWithHalo(geom.centerLine, primaryPaint);

    // 3. Horizontal proportion lines (hairline, brow, eye, nose, chin)
    drawLineWithHalo(geom.hairLine, secondaryPaint);
    drawLineWithHalo(geom.browLine, primaryPaint);
    drawLineWithHalo(geom.eyeLine, secondaryPaint);
    drawLineWithHalo(geom.noseLine, primaryPaint);
    drawLineWithHalo(geom.chinLine, secondaryPaint);

    // 4. Jaw contour
    final jawPath = Path()
      ..moveTo(geom.jawLeftTop.x, geom.jawLeftTop.y)
      ..lineTo(geom.jawLeftCorner.x, geom.jawLeftCorner.y)
      ..lineTo(geom.chinPoint.x, geom.chinPoint.y)
      ..lineTo(geom.jawRightCorner.x, geom.jawRightCorner.y)
      ..lineTo(geom.jawRightTop.x, geom.jawRightTop.y);
    canvas.drawPath(jawPath, shadowPaint);
    canvas.drawPath(jawPath, primaryPaint);

    // 5. Center anchor indicator
    final dotPaint = Paint()
      ..color = lineColor.withValues(alpha: opacity)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, (strokeWidth + 1.5).clamp(2.5, 5.5), dotPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LoomisPainter oldDelegate) =>
      oldDelegate.guide != guide ||
      oldDelegate.ghostMode != ghostMode ||
      oldDelegate.guideOpacity != guideOpacity ||
      oldDelegate.guideStrokeWidth != guideStrokeWidth ||
      oldDelegate.lineColor != lineColor;
}
