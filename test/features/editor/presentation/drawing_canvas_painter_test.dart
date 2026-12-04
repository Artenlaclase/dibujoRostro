import 'package:atelier_loomis/features/editor/domain/drawing_stroke.dart';
import 'package:atelier_loomis/features/editor/presentation/drawing_canvas_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolvePressureStrokeWidth', () {
    test('interpolates linearly between min and max pressure factors', () {
      const base = 4.0;
      expect(
        resolvePressureStrokeWidth(baseWidth: base, pressure: 0.0),
        closeTo(base * kMinPressureWidthFactor, 1e-6),
      );
      expect(
        resolvePressureStrokeWidth(baseWidth: base, pressure: 0.5),
        closeTo(base * 1.0, 1e-6),
      );
      expect(
        resolvePressureStrokeWidth(baseWidth: base, pressure: 1.0),
        closeTo(base * kMaxPressureWidthFactor, 1e-6),
      );
    });

    test('uses uniform midpoint width for mouse/touch fallback', () {
      const base = 3.0;
      expect(
        resolvePressureStrokeWidth(
          baseWidth: base,
          pressure: 1.0,
          isUniform: true,
        ),
        closeTo(base, 1e-6),
      );
    });
  });

  group('StrokePictureCache with variable pressure', () {
    test('records both uniform and variable-pressure strokes into ui.Picture', () {
      final cache = StrokePictureCache();
      addTearDown(cache.dispose);

      const strokes = [
        DrawingStroke(
          colorValue: 0xFFFFFFFF,
          baseWidth: 3.0,
          points: [
            StrokePoint(x: 10, y: 10),
            StrokePoint(x: 40, y: 30),
            StrokePoint(x: 80, y: 50),
          ],
        ),
        DrawingStroke(
          colorValue: 0xFF8C3A2B,
          baseWidth: 6.0,
          points: [
            StrokePoint(x: 15, y: 20, pressure: 0.2),
            StrokePoint(x: 50, y: 60, pressure: 0.65),
            StrokePoint(x: 90, y: 95, pressure: 0.95),
          ],
        ),
      ];

      final picture = cache.sync(strokes);
      expect(picture, isNotNull);
      expect(identical(cache.sync(strokes), picture), isTrue);
    });
  });
}
