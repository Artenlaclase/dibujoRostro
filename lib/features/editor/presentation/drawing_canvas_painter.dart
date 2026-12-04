import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../domain/drawing_stroke.dart';

/// Minimum and maximum width multipliers for stylus pressure interpolation.
const double kMinPressureWidthFactor = 0.4;
const double kMaxPressureWidthFactor = 1.6;

/// Minimum Euclidean distance (in logical pixels) between consecutive sampled
/// points during `onPointerMove`. Sub-threshold micro-jitter events are
/// coalesced to prevent redundant geometry and repaints (ADR-015).
const double kMinStrokePointDistancePx = 1.5;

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

/// Mutable, low-allocation buffer for the currently active stroke.
///
/// Drives [ActiveStrokePainter] directly via `CustomPainter(repaint:)` so
/// `onPointerMove` never triggers a widget rebuild of `EditorScreen`.
class ActiveStrokeNotifier extends ChangeNotifier {
  static const double _minDistSquared =
      kMinStrokePointDistancePx * kMinStrokePointDistancePx;

  final List<StrokePoint> _points = <StrokePoint>[];
  int _colorValue = 0xFFFFFFFF;
  double _baseWidth = 3.0;

  bool get isActive => _points.isNotEmpty;

  DrawingStroke? get currentStroke => _points.isEmpty
      ? null
      : DrawingStroke(
          points: _points,
          colorValue: _colorValue,
          baseWidth: _baseWidth,
        );

  void start({
    required StrokePoint point,
    required int colorValue,
    required double baseWidth,
  }) {
    _points
      ..clear()
      ..add(point);
    _colorValue = colorValue;
    _baseWidth = baseWidth;
    notifyListeners();
  }

  /// Appends [point] if it moved at least [kMinStrokePointDistancePx] from the
  /// previous point; returns `true` when accepted and `false` when coalesced.
  bool append(StrokePoint point) {
    if (_points.isEmpty) {
      return false;
    }
    final last = _points.last;
    final dx = point.x - last.x;
    final dy = point.y - last.y;
    if (dx * dx + dy * dy < _minDistSquared) {
      return false;
    }
    _points.add(point);
    notifyListeners();
    return true;
  }

  /// Finalizes and clears the active stroke, returning an immutable snapshot
  /// ready to be committed to `EditorController`.
  DrawingStroke? takeCommitted() {
    if (_points.isEmpty) {
      return null;
    }
    final committed = DrawingStroke(
      points: List<StrokePoint>.unmodifiable(_points),
      colorValue: _colorValue,
      baseWidth: _baseWidth,
    );
    _points.clear();
    notifyListeners();
    return committed;
  }

  void clear() {
    if (_points.isEmpty) {
      return;
    }
    _points.clear();
    notifyListeners();
  }
}

/// Renders only the cached [ui.Picture] of committed strokes inside its own
/// `RepaintBoundary`, so it never repaints during `onPointerMove`.
class CommittedStrokesPainter extends CustomPainter {
  const CommittedStrokesPainter({
    required this.cachedPicture,
    required this.strokeCount,
  });

  final ui.Picture? cachedPicture;
  final int strokeCount;

  @override
  void paint(Canvas canvas, Size size) {
    if (cachedPicture != null) {
      canvas.drawPicture(cachedPicture!);
    }
  }

  @override
  bool shouldRepaint(covariant CommittedStrokesPainter oldDelegate) =>
      !identical(oldDelegate.cachedPicture, cachedPicture) ||
      oldDelegate.strokeCount != strokeCount;
}

/// Renders only the live active stroke driven by [ActiveStrokeNotifier],
/// repainting directly via `repaint:` without rebuilding any widgets.
class ActiveStrokePainter extends CustomPainter {
  ActiveStrokePainter({required ActiveStrokeNotifier notifier})
    : _notifier = notifier,
      super(repaint: notifier);

  final ActiveStrokeNotifier _notifier;

  @override
  void paint(Canvas canvas, Size size) {
    final active = _notifier.currentStroke;
    if (active != null) {
      paintDrawingStroke(canvas, active);
    }
  }

  @override
  bool shouldRepaint(covariant ActiveStrokePainter oldDelegate) =>
      !identical(oldDelegate._notifier, _notifier);
}
