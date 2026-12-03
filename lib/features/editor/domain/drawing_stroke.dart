/// A single sampled pointer point along a freehand drawing stroke.
class StrokePoint {
  const StrokePoint({
    required this.x,
    required this.y,
    this.pressure = 1.0,
  });

  final double x;
  final double y;

  /// Normalized stylus/pointer pressure in `[0.0, 1.0]`.
  final double pressure;

  @override
  bool operator ==(Object other) =>
      other is StrokePoint &&
      other.x == x &&
      other.y == y &&
      other.pressure == pressure;

  @override
  int get hashCode => Object.hash(x, y, pressure);
}

/// Immutable freehand stroke drawn over the reference photo and Loomis guide.
class DrawingStroke {
  const DrawingStroke({
    required this.points,
    required this.colorValue,
    required this.baseWidth,
  });

  final List<StrokePoint> points;
  final int colorValue;
  final double baseWidth;

  DrawingStroke append(StrokePoint point) => DrawingStroke(
    points: List<StrokePoint>.unmodifiable([...points, point]),
    colorValue: colorValue,
    baseWidth: baseWidth,
  );
}
