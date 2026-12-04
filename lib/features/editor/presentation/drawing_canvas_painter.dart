import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../domain/drawing_stroke.dart';

/// Minimum and maximum width multipliers for stylus pressure interpolation.
const double kMinPressureWidthFactor = 0.4;
const double kMaxPressureWidthFactor = 1.6;

/// Computes the rendered stroke width for a given [baseWidth] and normalized
/// [pressure] (`0.0..1.0`).
///
/// When [isUniform] is `true` (mouse/touch fallback where every sample has
/// `pressure == 1.0`), returns the midpoint of the lerp (`1.0 * baseWidth`)
/// so lines stay uniform.
double resolvePressureStrokeWidth({
  required double baseWidth,
  required double pressure,
  bool isUniform = false,
}) {
  if (isUniform) {
    const midFactor = (kMinPressureWidthFactor + kMaxPressureWidthFactor) / 2.0;
    return baseWidth * midFactor;
  }
  final clamped = pressure.clamp(0.0, 1.0);
  final factor =
      kMinPressureWidthFactor +
      (kMaxPressureWidthFactor - kMinPressureWidthFactor) * clamped;
  return baseWidth * factor;
}

/// Draws a single [DrawingStroke] onto [canvas].
///
/// For pressure-sensitive stylus strokes (any point with `pressure < 1.0`),
/// segments the stroke by consecutive point pairs and interpolates the stroke
/// width from [kMinPressureWidthFactor] to [kMaxPressureWidthFactor].
/// For mouse/touch strokes (`pressure == 1.0` everywhere), renders a uniform
/// smoothed path at `baseWidth`.
void paintDrawingStroke(Canvas canvas, DrawingStroke stroke) {
  final points = stroke.points;
  if (points.isEmpty) {
    return;
  }

  final color = Color(stroke.colorValue);
  final isUniform = points.every((p) => p.pressure >= 0.999);

  if (points.length == 1) {
    final p = points.first;
    final width = resolvePressureStrokeWidth(
      baseWidth: stroke.baseWidth,
      pressure: p.pressure,
      isUniform: isUniform,
    );
    canvas.drawCircle(
      Offset(p.x, p.y),
      width / 2.0,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
    return;
  }

  if (isUniform) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = resolvePressureStrokeWidth(
        baseWidth: stroke.baseWidth,
        pressure: 1.0,
        isUniform: true,
      )
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final path = Path()..moveTo(points.first.x, points.first.y);
    for (var i = 1; i < points.length - 1; i++) {
      final current = points[i];
      final next = points[i + 1];
      final midX = (current.x + next.x) / 2.0;
      final midY = (current.y + next.y) / 2.0;
      path.quadraticBezierTo(current.x, current.y, midX, midY);
    }
    final last = points.last;
    path.lineTo(last.x, last.y);
    canvas.drawPath(path, paint);
    return;
  }

  // Variable-width stylus rendering: segment by consecutive pairs of points.
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  for (var i = 0; i < points.length - 1; i++) {
    final p1 = points[i];
    final p2 = points[i + 1];
    final segmentPressure = (p1.pressure + p2.pressure) / 2.0;
    paint.strokeWidth = resolvePressureStrokeWidth(
      baseWidth: stroke.baseWidth,
      pressure: segmentPressure,
    );
    final segmentPath = Path()
      ..moveTo(p1.x, p1.y)
      ..lineTo(p2.x, p2.y);
    canvas.drawPath(segmentPath, paint);
  }
}

/// Manages a cached [ui.Picture] containing all committed strokes so that
/// active drawing does not re-tessellate the full stroke history every frame.
class StrokePictureCache {
  ui.Picture? _picture;
  List<DrawingStroke>? _lastStrokes;

  ui.Picture? get picture => _picture;

  /// Re-records the cached picture only when [strokes] identity has changed.
  ui.Picture? sync(List<DrawingStroke> strokes) {
    if (identical(strokes, _lastStrokes)) {
      return _picture;
    }
    _picture?.dispose();
    _lastStrokes = strokes;
    if (strokes.isEmpty) {
      _picture = null;
      return null;
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (final stroke in strokes) {
      paintDrawingStroke(canvas, stroke);
    }
    _picture = recorder.endRecording();
    return _picture;
  }

  void dispose() {
    _picture?.dispose();
    _picture = null;
    _lastStrokes = null;
  }
}

/// Renders the cached [ui.Picture] of committed strokes plus the [activeStroke]
/// currently being drawn.
class DrawingCanvasPainter extends CustomPainter {
  const DrawingCanvasPainter({
    required this.cachedPicture,
    required this.activeStroke,
    required this.strokeCount,
  });

  final ui.Picture? cachedPicture;
  final DrawingStroke? activeStroke;
  final int strokeCount;

  @override
  void paint(Canvas canvas, Size size) {
    if (cachedPicture != null) {
      canvas.drawPicture(cachedPicture!);
    }
    if (activeStroke != null) {
      paintDrawingStroke(canvas, activeStroke!);
    }
  }

  @override
  bool shouldRepaint(covariant DrawingCanvasPainter oldDelegate) =>
      !identical(oldDelegate.cachedPicture, cachedPicture) ||
      oldDelegate.activeStroke != activeStroke ||
      oldDelegate.strokeCount != strokeCount;
}
