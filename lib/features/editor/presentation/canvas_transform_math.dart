import 'package:flutter/widgets.dart';

/// Pure math helpers for converting between viewport (screen) coordinates and
/// scene (untransformed canvas) coordinates under a `TransformationController`
/// [Matrix4] transform.
abstract final class CanvasTransformMath {
  static const double minScale = 1.0;
  static const double maxScale = 4.0;

  /// Maps a point in viewport coordinates into the untransformed scene space
  /// using the inverse of [transform].
  static Offset viewportToScene(Offset viewportPoint, Matrix4 transform) {
    final inverse = Matrix4.tryInvert(transform);
    if (inverse == null) {
      return viewportPoint;
    }
    return MatrixUtils.transformPoint(inverse, viewportPoint);
  }

  /// Scales a movement delta from viewport space into untransformed scene
  /// space so guide dragging matches pointer motion 1:1 at any zoom level.
  static Offset viewportDeltaToScene(Offset viewportDelta, Matrix4 transform) {
    final scale = transform.getMaxScaleOnAxis();
    if (scale <= 0) {
      return viewportDelta;
    }
    return viewportDelta / scale;
  }

  /// Applies a zoom factor [scaleFactor] and translation [panDelta] around
  /// [focalPoint] in viewport space, clamping scale to `[minScale, maxScale]`
  /// and keeping the scene within [viewportSize] bounds.
  static Matrix4 applyZoomAndPan({
    required Matrix4 current,
    required double scaleFactor,
    required Offset focalPoint,
    required Size viewportSize,
    Offset panDelta = Offset.zero,
    double minScale = CanvasTransformMath.minScale,
    double maxScale = CanvasTransformMath.maxScale,
  }) {
    final currentScale = current.getMaxScaleOnAxis();
    final targetScale = (currentScale * scaleFactor).clamp(minScale, maxScale);
    final appliedFactor = currentScale > 0 ? targetScale / currentScale : 1.0;

    final currentTx = current.storage[12];
    final currentTy = current.storage[13];

    // Keep focalPoint stationary while zooming, then add panDelta.
    final rawTx =
        focalPoint.dx - (focalPoint.dx - currentTx) * appliedFactor + panDelta.dx;
    final rawTy =
        focalPoint.dy - (focalPoint.dy - currentTy) * appliedFactor + panDelta.dy;

    final clamped = clampTranslation(
      tx: rawTx,
      ty: rawTy,
      scale: targetScale,
      viewportSize: viewportSize,
    );

    return Matrix4.identity()
      ..storage[0] = targetScale
      ..storage[5] = targetScale
      ..storage[12] = clamped.dx
      ..storage[13] = clamped.dy;
  }

  /// Clamps translation so the zoomed scene cannot be panned completely off
  /// screen; at scale `1.0` it snaps cleanly to `(0, 0)`.
  static Offset clampTranslation({
    required double tx,
    required double ty,
    required double scale,
    required Size viewportSize,
  }) {
    if (viewportSize.isEmpty || scale <= 1.0) {
      return Offset.zero;
    }
    final minTx = viewportSize.width * (1.0 - scale);
    final minTy = viewportSize.height * (1.0 - scale);
    return Offset(
      tx.clamp(minTx, 0.0),
      ty.clamp(minTy, 0.0),
    );
  }
}
