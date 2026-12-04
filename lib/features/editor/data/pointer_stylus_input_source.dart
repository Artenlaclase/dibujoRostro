import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/stylus_input_source.dart';

part 'pointer_stylus_input_source.g.dart';

/// Default [StylusInputSource] backed by Flutter's native [PointerEvent]
/// stream (via [Listener]).
///
/// Pressure normalization (ADR-011):
/// - For [StylusKind.stylus], pressure is normalized to `[0.0, 1.0]` using
///   `pressureMin` and `pressureMax`.
/// - For non-stylus devices (`mouse`, `touch`, `unknown`), `PointerEvent`
///   commonly reports a fixed `0.5` or `1.0`; we normalize it to `1.0` so
///   mouse/touch strokes render at full base width.
class PointerStylusInputSource implements StylusInputSource {
  final StreamController<StylusEvent> _controller =
      StreamController<StylusEvent>.broadcast(sync: true);

  @override
  Stream<StylusEvent> get events => _controller.stream;

  void handlePointerDown(PointerDownEvent event) {
    _emit(fromPointerEvent(event, StylusEventPhase.down));
  }

  void handlePointerMove(PointerMoveEvent event) {
    _emit(fromPointerEvent(event, StylusEventPhase.move));
  }

  void handlePointerUp(PointerUpEvent event) {
    _emit(fromPointerEvent(event, StylusEventPhase.up));
  }

  void handlePointerCancel(PointerCancelEvent event) {
    _emit(fromPointerEvent(event, StylusEventPhase.cancel));
  }

  void _emit(StylusEvent event) {
    if (!_controller.isClosed) {
      _controller.add(event);
    }
  }

  /// Converts a Flutter [PointerEvent] into a normalized [StylusEvent].
  static StylusEvent fromPointerEvent(
    PointerEvent event,
    StylusEventPhase phase,
  ) {
    final kind = _mapKind(event.kind);
    final pressure = _normalizePressure(event, kind);
    final isStylus = kind == StylusKind.stylus;

    return StylusEvent(
      position: event.localPosition,
      delta: event.delta,
      pressure: pressure,
      tilt: isStylus ? event.tilt : null,
      orientation: isStylus ? event.orientation : null,
      kind: kind,
      phase: phase,
      pointerId: event.pointer,
    );
  }

  static StylusKind _mapKind(PointerDeviceKind kind) => switch (kind) {
    PointerDeviceKind.stylus ||
    PointerDeviceKind.invertedStylus => StylusKind.stylus,
    PointerDeviceKind.touch => StylusKind.touch,
    PointerDeviceKind.mouse || PointerDeviceKind.trackpad => StylusKind.mouse,
    _ => StylusKind.unknown,
  };

  static double _normalizePressure(PointerEvent event, StylusKind kind) {
    if (kind != StylusKind.stylus) {
      return 1.0;
    }
    final range = event.pressureMax - event.pressureMin;
    if (range <= 0) {
      return event.pressure.clamp(0.0, 1.0);
    }
    return ((event.pressure - event.pressureMin) / range).clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    unawaited(_controller.close());
  }
}

/// Provides the platform [StylusInputSource] for an editor session.
///
/// Currently returns [PointerStylusInputSource] on all platforms (`stylet`
/// deferred per ADR-011).
@riverpod
StylusInputSource stylusInputSource(Ref ref, String faceId) {
  final source = PointerStylusInputSource();
  ref.onDispose(source.dispose);
  return source;
}
