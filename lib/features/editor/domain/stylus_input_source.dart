import 'dart:ui' show Offset;

/// Physical input device kind reported by a [StylusInputSource].
enum StylusKind {
  touch,
  mouse,
  stylus,
  unknown,
}

/// Lifecycle phase of a pointer/stylus interaction.
enum StylusEventPhase {
  down,
  move,
  up,
  cancel,
}

/// Immutable, platform-agnostic stylus/pointer sample.
///
/// [pressure] is normalized to `[0.0, 1.0]`.
/// [tilt] and [orientation] are in radians when reported by stylus hardware,
/// and `null` otherwise.
class StylusEvent {
  const StylusEvent({
    required this.position,
    required this.pressure,
    required this.kind,
    required this.phase,
    required this.pointerId,
    this.delta = Offset.zero,
    this.tilt,
    this.orientation,
  });

  final Offset position;
  final Offset delta;
  final double pressure;
  final double? tilt;
  final double? orientation;
  final StylusKind kind;
  final StylusEventPhase phase;
  final int pointerId;

  @override
  bool operator ==(Object other) =>
      other is StylusEvent &&
      other.position == position &&
      other.delta == delta &&
      other.pressure == pressure &&
      other.tilt == tilt &&
      other.orientation == orientation &&
      other.kind == kind &&
      other.phase == phase &&
      other.pointerId == pointerId;

  @override
  int get hashCode => Object.hash(
    position,
    delta,
    pressure,
    tilt,
    orientation,
    kind,
    phase,
    pointerId,
  );

  @override
  String toString() =>
      'StylusEvent(phase: $phase, kind: $kind, pos: $position, '
      'pressure: ${pressure.toStringAsFixed(2)}, tilt: $tilt, '
      'orientation: $orientation)';
}

/// Abstraction for streaming normalized stylus/pointer events into the editor.
abstract class StylusInputSource {
  Stream<StylusEvent> get events;

  void dispose();
}
