import 'dart:math' as math;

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

/// A line segment between [start] and [end] in local (pre-rotation) or
/// canvas coordinates.
class LoomisSegment {
  const LoomisSegment(this.start, this.end);

  final LoomisPoint start;
  final LoomisPoint end;
}

/// Computed Loomis construction landmarks in canvas pixel coordinates (prior
/// to applying the head tilt rotation around [center]).
class LoomisGeometry {
  const LoomisGeometry({
    required this.center,
    required this.radiusPx,
    required this.tiltRad,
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
  });

  /// Computes all Loomis proportions for [guide] inside a canvas of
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
  }) {
    final minDim = math.min(canvasWidth, canvasHeight);
    final r = radius * minDim;
    final cx = centerX * canvasWidth;
    final cy = centerY * canvasHeight;
    final tiltRad = tiltDeg * math.pi / 180.0;

    // Classic Loomis thirds: hairline is at -0.66R above the brow (equator).
    final hairY = -0.66 * r;
    final browY = 0.0;
    final eyeY = eyeLineFactor * r;
    final noseY = noseLineFactor * r;
    final chinY = chinLineFactor * r;

    double chordHalfWidth(double y) {
      final sq = r * r - y * y;
      return sq > 0 ? math.sqrt(sq) : r * 0.5;
    }

    final hairHalf = chordHalfWidth(hairY);
    final eyeHalf = chordHalfWidth(eyeY);
    final noseHalf = math.max(chordHalfWidth(noseY), jawWidthFactor * r * 0.88);
    final chinHalf = jawWidthFactor * r * 0.35;

    final jawHalfWidth = jawWidthFactor * r;
    final jawTopY = 0.32 * r;
    final jawTopHalf = math.max(chordHalfWidth(jawTopY), jawHalfWidth);
    final jawCornerY = noseY + (chinY - noseY) * 0.42;

    LoomisPoint pt(double dx, double dy) => LoomisPoint(cx + dx, cy + dy);

    return LoomisGeometry(
      center: LoomisPoint(cx, cy),
      radiusPx: r,
      tiltRad: tiltRad,
      centerLine: LoomisSegment(
        pt(0, -1.15 * r),
        pt(0, chinY + 0.12 * r),
      ),
      hairLine: LoomisSegment(pt(-hairHalf, hairY), pt(hairHalf, hairY)),
      browLine: LoomisSegment(pt(-r, browY), pt(r, browY)),
      eyeLine: LoomisSegment(pt(-eyeHalf, eyeY), pt(eyeHalf, eyeY)),
      noseLine: LoomisSegment(pt(-noseHalf, noseY), pt(noseHalf, noseY)),
      chinLine: LoomisSegment(pt(-chinHalf, chinY), pt(chinHalf, chinY)),
      jawLeftTop: pt(-jawTopHalf, jawTopY),
      jawLeftCorner: pt(-jawHalfWidth, jawCornerY),
      chinPoint: pt(0, chinY),
      jawRightCorner: pt(jawHalfWidth, jawCornerY),
      jawRightTop: pt(jawTopHalf, jawTopY),
    );
  }

  final LoomisPoint center;
  final double radiusPx;
  final double tiltRad;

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
}
