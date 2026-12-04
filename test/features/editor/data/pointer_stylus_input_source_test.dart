import 'package:atelier_loomis/features/editor/data/pointer_stylus_input_source.dart';
import 'package:atelier_loomis/features/editor/domain/editor_controller.dart';
import 'package:atelier_loomis/features/editor/domain/stylus_input_source.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PointerStylusInputSource', () {
    test('normalizes stylus pressure to 0..1 and forwards tilt/orientation', () {
      const pointer = PointerDownEvent(
        pointer: 7,
        kind: PointerDeviceKind.stylus,
        position: Offset(120, 80),
        pressure: 0.6,
        pressureMin: 0.2,
        tilt: 0.45,
        orientation: 1.2,
      );

      final event = PointerStylusInputSource.fromPointerEvent(
        pointer,
        StylusEventPhase.down,
      );

      expect(event.kind, StylusKind.stylus);
      expect(event.phase, StylusEventPhase.down);
      expect(event.position, const Offset(120, 80));
      expect(event.pressure, closeTo(0.5, 1e-6));
      expect(event.tilt, closeTo(0.45, 1e-6));
      expect(event.orientation, closeTo(1.2, 1e-6));
      expect(event.pointerId, 7);
    });

    test('forces pressure to 1.0 and null tilt/orientation for mouse/touch', () {
      const mouse = PointerMoveEvent(
        pointer: 1,
        kind: PointerDeviceKind.mouse,
        position: Offset(50, 60),
        delta: Offset(5, -3),
        pressure: 0.5,
        tilt: 0.3,
        orientation: 0.8,
      );

      final event = PointerStylusInputSource.fromPointerEvent(
        mouse,
        StylusEventPhase.move,
      );

      expect(event.kind, StylusKind.mouse);
      expect(event.pressure, 1.0);
      expect(event.tilt, isNull);
      expect(event.orientation, isNull);
      expect(event.delta, const Offset(5, -3));
    });

    test('streams StylusEvent into EditorController preserving StrokePoint data', () {
      final source = PointerStylusInputSource();
      addTearDown(source.dispose);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final controller = container.read(
        editorControllerProvider('face-1').notifier,
      );
      final sub = source.events.listen(controller.recordStrokePoint);
      addTearDown(sub.cancel);

      source
        ..handlePointerDown(
          const PointerDownEvent(
            pointer: 3,
            kind: PointerDeviceKind.stylus,
            position: Offset(10, 20),
            pressure: 0.35,
            tilt: 0.25,
            orientation: 0.9,
          ),
        )
        ..handlePointerMove(
          const PointerMoveEvent(
            pointer: 3,
            kind: PointerDeviceKind.stylus,
            position: Offset(25, 40),
            pressure: 0.85,
            tilt: 0.4,
            orientation: 1.1,
          ),
        )
        ..handlePointerUp(
          const PointerUpEvent(
            pointer: 3,
            kind: PointerDeviceKind.stylus,
            position: Offset(25, 40),
          ),
        );

      final strokes = container.read(editorControllerProvider('face-1')).strokes;
      expect(strokes.length, 1);
      expect(strokes.first.points.length, 2);
      expect(strokes.first.points[0].pressure, closeTo(0.35, 1e-6));
      expect(strokes.first.points[0].tilt, closeTo(0.25, 1e-6));
      expect(strokes.first.points[0].orientation, closeTo(0.9, 1e-6));
      expect(strokes.first.points[1].pressure, closeTo(0.85, 1e-6));
      expect(strokes.first.points[1].tilt, closeTo(0.4, 1e-6));
    });
  });
}
