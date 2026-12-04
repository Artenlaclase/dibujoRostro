import 'package:atelier_loomis/features/editor/presentation/canvas_transform_math.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CanvasTransformMath', () {
    test('viewportToScene inverts scale and translation accurately', () {
      // Scene -> Viewport: x' = 2*x - 50, y' = 2*y - 80
      // Inverse:           x  = (x' + 50)/2, y = (y' + 80)/2
      final matrix = Matrix4.identity()
        ..storage[0] = 2.0
        ..storage[5] = 2.0
        ..storage[12] = -50.0
        ..storage[13] = -80.0;

      final scene = CanvasTransformMath.viewportToScene(
        const Offset(100, 100),
        matrix,
      );

      expect(scene.dx, closeTo(75.0, 1e-6));
      expect(scene.dy, closeTo(90.0, 1e-6));
    });

    test('viewportDeltaToScene scales delta inversely with zoom level', () {
      final matrix = Matrix4.identity()
        ..storage[0] = 2.5
        ..storage[5] = 2.5;

      final delta = CanvasTransformMath.viewportDeltaToScene(
        const Offset(25, -50),
        matrix,
      );

      expect(delta.dx, closeTo(10.0, 1e-6));
      expect(delta.dy, closeTo(-20.0, 1e-6));
    });

    test('applyZoomAndPan keeps focal point fixed and clamps scale/bounds', () {
      const viewport = Size(300, 400);
      const focal = Offset(150, 200);

      final zoomed = CanvasTransformMath.applyZoomAndPan(
        current: Matrix4.identity(),
        scaleFactor: 2.0,
        focalPoint: focal,
        viewportSize: viewport,
      );

      expect(zoomed.getMaxScaleOnAxis(), closeTo(2.0, 1e-6));
      // Focal point in viewport must still map back to (150, 200) in scene!
      final mappedFocal = CanvasTransformMath.viewportToScene(focal, zoomed);
      expect(mappedFocal.dx, closeTo(150.0, 1e-6));
      expect(mappedFocal.dy, closeTo(200.0, 1e-6));

      // Clamps above maxScale (4.0)
      final overZoomed = CanvasTransformMath.applyZoomAndPan(
        current: zoomed,
        scaleFactor: 10.0,
        focalPoint: focal,
        viewportSize: viewport,
      );
      expect(
        overZoomed.getMaxScaleOnAxis(),
        closeTo(CanvasTransformMath.maxScale, 1e-6),
      );

      // Clamps below minScale (1.0) and resets translation to (0, 0)
      final underZoomed = CanvasTransformMath.applyZoomAndPan(
        current: zoomed,
        scaleFactor: 0.1,
        focalPoint: focal,
        viewportSize: viewport,
      );
      expect(underZoomed.getMaxScaleOnAxis(), closeTo(1.0, 1e-6));
      expect(underZoomed.storage[12], closeTo(0.0, 1e-6));
      expect(underZoomed.storage[13], closeTo(0.0, 1e-6));
    });
  });
}
