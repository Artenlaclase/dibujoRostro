import 'dart:math' as math;

import 'loomis_guide.dart';

/// Pure-Dart 2D point used by [LoomisGeometry] so domain math stays free of
/// Flutter widget dependencies.
class LoomisPoint {
  const LoomisPoint(this.x, this.y);

  final double x;
  final double y;

  @override
  bool operator ==(Object other) =>
      other is LoomisPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'LoomisPoint($x, $y)';
}

/// A line segment between [start] and [end] in pre-rotation canvas coordinates.
class LoomisSegment {
  const LoomisSegment(this.start, this.end);

  final LoomisPoint start;
  final LoomisPoint end;
}

/// Computed Loomis construction landmarks in canvas pixel coordinates (prior
/// to applying the head tilt rotation around [center]).
class LoomisGeometry {
  const LoomisGeometry({
    required this.viewType,
    required this.center,
    required this.radiusPx,
    required this.tiltRad,
    required this.sphereWidthScale,
    required this.centerLineOffsetX,
    required this.centerLine,
    required this.hairLine,
    required this.browLine,
    required this.eyeLine,
    required this.noseLine,
    required this.chinLine,
    required this.jawLeftTop,
    required this.jawLeftCorner,
    required this.chinPoint,
    required this.jawRightCorner,
    required this.jawRightTop,
    required this.sidePlaneCenter,
    required this.sidePlaneRadiusX,
    required this.sidePlaneRadiusY,
    required this.earLine,
    required this.profileForehead,
    required this.profileNoseTip,
    required this.profileNoseBase,
    required this.profileMouthPoint,
    required this.profileChinPoint,
    required this.profileJawAngle,
  });

  /// Convenience factory from a [LoomisGuide] instance.
  factory LoomisGeometry.fromGuide({
    required LoomisGuide guide,
    required double canvasWidth,
    required double canvasHeight,
  }) => LoomisGeometry.compute(
    viewType: guide.viewType,
    centerX: guide.centerX,
    centerY: guide.centerY,
    radius: guide.radius,
    tiltDeg: guide.tiltDeg,
    eyeLineFactor: guide.eyeLineFactor,
    noseLineFactor: guide.noseLineFactor,
    chinLineFactor: guide.chinLineFactor,
    jawWidthFactor: guide.jawWidthFactor,
    facingDirection: guide.facingDirection,
    threeQuarterShiftFactor: guide.threeQuarterShiftFactor,
    noseOffsetX: guide.noseOffsetX,
    jawOffsetX: guide.jawOffsetX,
    earCenterX: guide.earCenterX,
    canvasWidth: canvasWidth,
    canvasHeight: canvasHeight,
  );

  /// Computes all Loomis proportions inside a canvas of
  /// [canvasWidth] x [canvasHeight] pixels.
  factory LoomisGeometry.compute({
    required double centerX,
    required double centerY,
    required double radius,
    required double tiltDeg,
    required double eyeLineFactor,
    required double noseLineFactor,
    required double chinLineFactor,
    required double jawWidthFactor,
    required double canvasWidth,
    required double canvasHeight,
    LoomisViewType viewType = LoomisViewType.frontal,
    double facingDirection = 1.0,
    double threeQuarterShiftFactor = 0.38,
    double noseOffsetX = 1.22,
    double jawOffsetX = 0.88,
    double earCenterX = -0.18,
  }) {
    final minDim = math.min(canvasWidth, canvasHeight);
    final r = radius * minDim;
    final cx = centerX * canvasWidth;
    final cy = centerY * canvasHeight;
    final tiltRad = tiltDeg * math.pi / 180.0;
    final facing = facingDirection >= 0 ? 1.0 : -1.0;

    // Classic Loomis thirds: hairline is at -0.66R above the brow (equator).
    final hairY = -0.66 * r;
    const browY = 0.0;
    final eyeY = eyeLineFactor * r;
    final noseY = noseLineFactor * r;
    final chinY = chinLineFactor * r;

    double chordHalfWidth(double y) {
      final sq = r * r - y * y;
      return sq > 0 ? math.sqrt(sq) : r * 0.5;
    }

    LoomisPoint pt(double dx, double dy) => LoomisPoint(cx + dx, cy + dy);

    final sphereWidthScale = switch (viewType) {
      LoomisViewType.threeQuarter => 0.92,
      LoomisViewType.frontal || LoomisViewType.profile => 1.0,
    };

    final centerLineOffsetX = switch (viewType) {
      LoomisViewType.threeQuarter => facing * threeQuarterShiftFactor * r,
      LoomisViewType.frontal || LoomisViewType.profile => 0.0,
    };

    final hairHalf = chordHalfWidth(hairY) * sphereWidthScale;
    final eyeHalf = chordHalfWidth(eyeY) * sphereWidthScale;
    final noseHalf =
        math.max(chordHalfWidth(noseY), jawWidthFactor * r * 0.88) *
        sphereWidthScale;
    final chinHalf = jawWidthFactor * r * 0.35;

    final jawHalfWidth = jawWidthFactor * r;
    final jawTopY = 0.32 * r;
    final jawTopHalf =
        math.max(chordHalfWidth(jawTopY), jawHalfWidth) * sphereWidthScale;
    final jawCornerY = noseY + (chinY - noseY) * 0.42;

    // Side-plane ellipse (used for both 3/4 and profile views)
    final sidePlaneRadiusY = 0.66 * r;
    final double sidePlaneRadiusX;
    final LoomisPoint sidePlaneCenter;
    if (viewType == LoomisViewType.threeQuarter) {
      sidePlaneRadiusX = 0.42 * r;
      sidePlaneCenter = pt(-facing * 0.44 * r, 0);
    } else {
      sidePlaneRadiusX = sidePlaneRadiusY;
      sidePlaneCenter = pt(facing * earCenterX * r, 0);
    }

    // Profile-specific construction landmarks
    final earX = facing * earCenterX * r;
    final jawFrontX = facing * jawOffsetX * r;
    final noseTipX = facing * noseOffsetX * r;
    final mouthY = noseY + (chinY - noseY) * 0.38;

    final earLine = LoomisSegment(
      pt(earX, -0.78 * r),
      pt(earX, jawCornerY),
    );

    final profileForehead = pt(facing * r * 0.96, browY);
    final profileNoseTip = pt(noseTipX, noseY);
    final profileNoseBase = pt(jawFrontX, noseY);
    final profileMouthPoint = pt(jawFrontX * 1.04, mouthY);
    final profileChinPoint = pt(jawFrontX, chinY);
    final profileJawAngle = pt(earX, jawCornerY);

    // Horizontal lines adapt to profile span when in profile mode
    final LoomisSegment hairLine;
    final LoomisSegment browLine;
    final LoomisSegment eyeLine;
    final LoomisSegment noseLine;
    final LoomisSegment chinLine;

    if (viewType == LoomisViewType.profile) {
      hairLine = LoomisSegment(pt(earX, hairY), pt(facing * 0.88 * r, hairY));
      browLine = LoomisSegment(pt(earX, browY), pt(facing * r, browY));
      eyeLine = LoomisSegment(pt(earX, eyeY), pt(facing * 0.98 * r, eyeY));
      noseLine = LoomisSegment(pt(earX, noseY), profileNoseTip);
      chinLine = LoomisSegment(pt(earX, chinY), profileChinPoint);
    } else {
      hairLine = LoomisSegment(pt(-hairHalf, hairY), pt(hairHalf, hairY));
      browLine = LoomisSegment(
        pt(-r * sphereWidthScale, browY),
        pt(r * sphereWidthScale, browY),
      );
      eyeLine = LoomisSegment(pt(-eyeHalf, eyeY), pt(eyeHalf, eyeY));
      noseLine = LoomisSegment(pt(-noseHalf, noseY), pt(noseHalf, noseY));
      chinLine = LoomisSegment(
        pt(centerLineOffsetX - chinHalf, chinY),
        pt(centerLineOffsetX + chinHalf, chinY),
      );
    }

    // Jaw contour (symmetric in frontal, shifted toward facing side in 3/4)
    final chinX = viewType == LoomisViewType.threeQuarter
        ? centerLineOffsetX
        : 0.0;
    final leftJawCornerX = viewType == LoomisViewType.threeQuarter
        ? -jawHalfWidth * (facing > 0 ? 0.92 : 0.72)
        : -jawHalfWidth;
    final rightJawCornerX = viewType == LoomisViewType.threeQuarter
        ? jawHalfWidth * (facing > 0 ? 0.72 : 0.92)
        : jawHalfWidth;

    return LoomisGeometry(
      viewType: viewType,
      center: LoomisPoint(cx, cy),
      radiusPx: r,
      tiltRad: tiltRad,
      sphereWidthScale: sphereWidthScale,
      centerLineOffsetX: centerLineOffsetX,
      centerLine: LoomisSegment(
        pt(centerLineOffsetX, -1.15 * r),
        pt(centerLineOffsetX, chinY + 0.12 * r),
      ),
      hairLine: hairLine,
      browLine: browLine,
      eyeLine: eyeLine,
      noseLine: noseLine,
      chinLine: chinLine,
      jawLeftTop: pt(-jawTopHalf, jawTopY),
      jawLeftCorner: pt(leftJawCornerX, jawCornerY),
      chinPoint: pt(chinX, chinY),
      jawRightCorner: pt(rightJawCornerX, jawCornerY),
      jawRightTop: pt(jawTopHalf, jawTopY),
      sidePlaneCenter: sidePlaneCenter,
      sidePlaneRadiusX: sidePlaneRadiusX,
      sidePlaneRadiusY: sidePlaneRadiusY,
      earLine: earLine,
      profileForehead: profileForehead,
      profileNoseTip: profileNoseTip,
      profileNoseBase: profileNoseBase,
      profileMouthPoint: profileMouthPoint,
      profileChinPoint: profileChinPoint,
      profileJawAngle: profileJawAngle,
    );
  }

  final LoomisViewType viewType;
  final LoomisPoint center;
  final double radiusPx;
  final double tiltRad;
  final double sphereWidthScale;
  final double centerLineOffsetX;

  final LoomisSegment centerLine;
  final LoomisSegment hairLine;
  final LoomisSegment browLine;
  final LoomisSegment eyeLine;
  final LoomisSegment noseLine;
  final LoomisSegment chinLine;

  final LoomisPoint jawLeftTop;
  final LoomisPoint jawLeftCorner;
  final LoomisPoint chinPoint;
  final LoomisPoint jawRightCorner;
  final LoomisPoint jawRightTop;

  // 3/4 & profile side-plane construction
  final LoomisPoint sidePlaneCenter;
  final double sidePlaneRadiusX;
  final double sidePlaneRadiusY;

  // Profile-specific construction landmarks
  final LoomisSegment earLine;
  final LoomisPoint profileForehead;
  final LoomisPoint profileNoseTip;
  final LoomisPoint profileNoseBase;
  final LoomisPoint profileMouthPoint;
  final LoomisPoint profileChinPoint;
  final LoomisPoint profileJawAngle;
}
