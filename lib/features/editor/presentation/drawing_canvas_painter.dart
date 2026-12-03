import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../domain/drawing_stroke.dart';

/// Draws a single [DrawingStroke] onto [canvas] using smoothed quadratic
/// segments.
void paintDrawingStroke(Canvas canvas, DrawingStroke stroke) {
  final points = stroke.points;
  if (points.isEmpty) {
    return;
  }

  final color = Color(stroke.colorValue);

  if (points.length == 1) {
    final p = points.first;
    final radius = (stroke.baseWidth * p.pressure.clamp(0.25, 1.5)) / 2;
    canvas.drawCircle(
      Offset(p.x, p.y),
      radius,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
    return;
  }

  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke.baseWidth
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  final path = Path()..moveTo(points.first.x, points.first.y);
  for (var i = 1; i < points.length - 1; i++) {
    final current = points[i];
    final next = points[i + 1];
    final midX = (current.x + next.x) / 2;
    final midY = (current.y + next.y) / 2;
    path.quadraticBezierTo(current.x, current.y, midX, midY);
  }
  final last = points.last;
  path.lineTo(last.x, last.y);
  canvas.drawPath(path, paint);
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
