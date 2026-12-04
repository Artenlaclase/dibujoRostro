import 'package:flutter/material.dart';

import '../domain/loomis_geometry.dart';
import '../domain/loomis_guide.dart';

/// Paints the vector Loomis head construction guide (frontal, 3/4, or profile)
/// over the reference photo.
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

    final geom = LoomisGeometry.fromGuide(
      guide: guide,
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

    switch (geom.viewType) {
      case LoomisViewType.frontal:
        _paintFrontal(
          canvas: canvas,
          geom: geom,
          center: center,
          primaryPaint: primaryPaint,
          secondaryPaint: secondaryPaint,
          shadowPaint: shadowPaint,
        );
      case LoomisViewType.threeQuarter:
        _paintThreeQuarter(
          canvas: canvas,
          geom: geom,
          center: center,
          primaryPaint: primaryPaint,
          secondaryPaint: secondaryPaint,
          shadowPaint: shadowPaint,
        );
      case LoomisViewType.profile:
        _paintProfile(
          canvas: canvas,
          geom: geom,
          center: center,
          primaryPaint: primaryPaint,
          secondaryPaint: secondaryPaint,
          shadowPaint: shadowPaint,
        );
    }

    // Center anchor indicator
    final dotPaint = Paint()
      ..color = lineColor.withValues(alpha: opacity)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, (strokeWidth + 1.5).clamp(2.5, 5.5), dotPaint);

    canvas.restore();
  }

  void _drawLineWithHalo(
    Canvas canvas,
    LoomisSegment segment,
    Paint paint,
    Paint shadowPaint,
  ) {
    final p1 = Offset(segment.start.x, segment.start.y);
    final p2 = Offset(segment.end.x, segment.end.y);
    canvas.drawLine(p1, p2, shadowPaint);
    canvas.drawLine(p1, p2, paint);
  }

  void _paintFrontal({
    required Canvas canvas,
    required LoomisGeometry geom,
    required Offset center,
    required Paint primaryPaint,
    required Paint secondaryPaint,
    required Paint shadowPaint,
  }) {
    // 1. Cranial sphere
    canvas.drawCircle(center, geom.radiusPx, shadowPaint);
    canvas.drawCircle(center, geom.radiusPx, primaryPaint);

    // 2. Vertical center line
    _drawLineWithHalo(canvas, geom.centerLine, primaryPaint, shadowPaint);

    // 3. Horizontal proportion lines (hairline, brow, eye, nose, chin)
    _drawLineWithHalo(canvas, geom.hairLine, secondaryPaint, shadowPaint);
    _drawLineWithHalo(canvas, geom.browLine, primaryPaint, shadowPaint);
    _drawLineWithHalo(canvas, geom.eyeLine, secondaryPaint, shadowPaint);
    _drawLineWithHalo(canvas, geom.noseLine, primaryPaint, shadowPaint);
    _drawLineWithHalo(canvas, geom.chinLine, secondaryPaint, shadowPaint);

    // 4. Jaw contour
    final jawPath = Path()
      ..moveTo(geom.jawLeftTop.x, geom.jawLeftTop.y)
      ..lineTo(geom.jawLeftCorner.x, geom.jawLeftCorner.y)
      ..lineTo(geom.chinPoint.x, geom.chinPoint.y)
      ..lineTo(geom.jawRightCorner.x, geom.jawRightCorner.y)
      ..lineTo(geom.jawRightTop.x, geom.jawRightTop.y);
    canvas.drawPath(jawPath, shadowPaint);
    canvas.drawPath(jawPath, primaryPaint);
  }

  void _paintThreeQuarter({
    required Canvas canvas,
    required LoomisGeometry geom,
    required Offset center,
    required Paint primaryPaint,
    required Paint secondaryPaint,
    required Paint shadowPaint,
  }) {
    // 1. Slightly flattened cranial sphere (occluded side foreshortened)
    final sphereRect = Rect.fromCenter(
      center: center,
      width: geom.radiusPx * 2 * geom.sphereWidthScale,
      height: geom.radiusPx * 2,
    );
    canvas.drawOval(sphereRect, shadowPaint);
    canvas.drawOval(sphereRect, primaryPaint);

    // 2. Side-plane oval on the near side of the skull
    final sideOval = Rect.fromCenter(
      center: Offset(geom.sidePlaneCenter.x, geom.sidePlaneCenter.y),
      width: geom.sidePlaneRadiusX * 2,
      height: geom.sidePlaneRadiusY * 2,
    );
    canvas.drawOval(sideOval, shadowPaint);
    canvas.drawOval(sideOval, secondaryPaint);

    // 3. Shifted vertical center axis
    _drawLineWithHalo(canvas, geom.centerLine, primaryPaint, shadowPaint);

    // 4. Horizontal proportion lines
    _drawLineWithHalo(canvas, geom.hairLine, secondaryPaint, shadowPaint);
    _drawLineWithHalo(canvas, geom.browLine, primaryPaint, shadowPaint);
    _drawLineWithHalo(canvas, geom.eyeLine, secondaryPaint, shadowPaint);
    _drawLineWithHalo(canvas, geom.noseLine, primaryPaint, shadowPaint);
    _drawLineWithHalo(canvas, geom.chinLine, secondaryPaint, shadowPaint);

    // 5. Asymmetric 3/4 jaw contour converging to the shifted chin
    final jawPath = Path()
      ..moveTo(geom.jawLeftTop.x, geom.jawLeftTop.y)
      ..lineTo(geom.jawLeftCorner.x, geom.jawLeftCorner.y)
      ..lineTo(geom.chinPoint.x, geom.chinPoint.y)
      ..lineTo(geom.jawRightCorner.x, geom.jawRightCorner.y)
      ..lineTo(geom.jawRightTop.x, geom.jawRightTop.y);
    canvas.drawPath(jawPath, shadowPaint);
    canvas.drawPath(jawPath, primaryPaint);
  }

  void _paintProfile({
    required Canvas canvas,
    required LoomisGeometry geom,
    required Offset center,
    required Paint primaryPaint,
    required Paint secondaryPaint,
    required Paint shadowPaint,
  }) {
    // 1. Cranial sphere
    canvas.drawCircle(center, geom.radiusPx, shadowPaint);
    canvas.drawCircle(center, geom.radiusPx, primaryPaint);

    // 2. Side-plane circle centered on the ear axis
    final sideCenter = Offset(geom.sidePlaneCenter.x, geom.sidePlaneCenter.y);
    canvas.drawCircle(sideCenter, geom.sidePlaneRadiusY, shadowPaint);
    canvas.drawCircle(sideCenter, geom.sidePlaneRadiusY, secondaryPaint);

    // 3. Vertical ear axis down to the jaw hinge
    _drawLineWithHalo(canvas, geom.earLine, primaryPaint, shadowPaint);

    // 4. Horizontal proportion lines (hairline, brow, eye, nose, chin)
    _drawLineWithHalo(canvas, geom.hairLine, secondaryPaint, shadowPaint);
    _drawLineWithHalo(canvas, geom.browLine, primaryPaint, shadowPaint);
    _drawLineWithHalo(canvas, geom.eyeLine, secondaryPaint, shadowPaint);
    _drawLineWithHalo(canvas, geom.noseLine, primaryPaint, shadowPaint);
    _drawLineWithHalo(canvas, geom.chinLine, secondaryPaint, shadowPaint);

    // 5. Jawline from ear axis -> jaw hinge -> chin
    final jawPath = Path()
      ..moveTo(sideCenter.dx, sideCenter.dy)
      ..lineTo(geom.profileJawAngle.x, geom.profileJawAngle.y)
      ..lineTo(geom.profileChinPoint.x, geom.profileChinPoint.y);
    canvas.drawPath(jawPath, shadowPaint);
    canvas.drawPath(jawPath, primaryPaint);

    // 6. Profile nose & mouth guide triangle/contour
    final facialProfilePath = Path()
      ..moveTo(geom.profileForehead.x, geom.profileForehead.y)
      ..lineTo(geom.profileNoseTip.x, geom.profileNoseTip.y)
      ..lineTo(geom.profileNoseBase.x, geom.profileNoseBase.y)
      ..lineTo(geom.profileMouthPoint.x, geom.profileMouthPoint.y)
      ..lineTo(geom.profileChinPoint.x, geom.profileChinPoint.y);
    canvas.drawPath(facialProfilePath, shadowPaint);
    canvas.drawPath(facialProfilePath, primaryPaint);
  }

  @override
  bool shouldRepaint(covariant LoomisPainter oldDelegate) =>
      oldDelegate.guide != guide ||
      oldDelegate.ghostMode != ghostMode ||
      oldDelegate.guideOpacity != guideOpacity ||
      oldDelegate.guideStrokeWidth != guideStrokeWidth ||
      oldDelegate.lineColor != lineColor;
}
