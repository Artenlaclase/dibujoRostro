import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:meta/meta.dart';

import 'detected_face_landmarks.dart';
import 'loomis_guide.dart';

/// Maps detected facial landmarks (in original image pixels) to a normalized
/// [LoomisGuide] aligned with a canvas displaying the photo using
/// `BoxFit.cover`.
class LoomisAutoFitter {
  const LoomisAutoFitter();

  /// Maps a [point] from original [imageSize] pixel coordinates into
  /// [canvasSize] pixel coordinates replicating `BoxFit.cover` scaling and
  /// center-cropping.
  @visibleForTesting
  static Offset mapPointToCanvas({
    required Offset point,
    required Size imageSize,
    required Size canvasSize,
  }) {
    if (imageSize.width <= 0 ||
        imageSize.height <= 0 ||
        canvasSize.width <= 0 ||
        canvasSize.height <= 0) {
      return Offset.zero;
    }

    final scale = math.max(
      canvasSize.width / imageSize.width,
      canvasSize.height / imageSize.height,
    );
    final offsetX = (canvasSize.width - imageSize.width * scale) / 2.0;
    final offsetY = (canvasSize.height - imageSize.height * scale) / 2.0;

    return Offset(
      point.dx * scale + offsetX,
      point.dy * scale + offsetY,
    );
  }

  /// Computes a [LoomisGuide] fitted to [landmarks] on a canvas of
  /// [canvasSize] displaying an image of native dimensions [imageSize].
  LoomisGuide fit({
    required DetectedFaceLandmarks landmarks,
    required Size imageSize,
    required Size canvasSize,
  }) {
    if (imageSize.width <= 0 ||
        imageSize.height <= 0 ||
        canvasSize.width <= 0 ||
        canvasSize.height <= 0) {
      return const LoomisGuide();
    }

    Offset toCanvas(Offset p) => mapPointToCanvas(
      point: p,
      imageSize: imageSize,
      canvasSize: canvasSize,
    );

    final leftEye = toCanvas(landmarks.leftEye);
    final rightEye = toCanvas(landmarks.rightEye);
    final noseBase = toCanvas(landmarks.noseBase);
    final chin = toCanvas(landmarks.chin);
    final leftEar = landmarks.leftEar != null
        ? toCanvas(landmarks.leftEar!)
        : null;
    final rightEar = landmarks.rightEar != null
        ? toCanvas(landmarks.rightEar!)
        : null;

    final boxTopLeft = toCanvas(landmarks.boundingBox.topLeft);
    final boxBottomRight = toCanvas(landmarks.boundingBox.bottomRight);
    final boxWidthCanvas = (boxBottomRight.dx - boxTopLeft.dx).abs();

    // 1. Center anchored at the midpoint between the eyes in canvas coords.
    final eyeMid = Offset(
      (leftEye.dx + rightEye.dx) / 2.0,
      (leftEye.dy + rightEye.dy) / 2.0,
    );
    final centerX = (eyeMid.dx / canvasSize.width).clamp(0.05, 0.95);
    final centerY = (eyeMid.dy / canvasSize.height).clamp(0.05, 0.95);

    // 2. Cranial sphere radius: prefer ear-to-ear span, else inter-ocular span.
    final minDim = math.min(canvasSize.width, canvasSize.height);
    final double rawRadiusPx;
    if (leftEar != null && rightEar != null) {
      rawRadiusPx = (rightEar - leftEar).distance * 0.52;
    } else {
      final eyeDist = (rightEye - leftEye).distance;
      rawRadiusPx = eyeDist > 1.0 ? eyeDist * 1.15 : boxWidthCanvas * 0.5;
    }

    final normalizedRadius = (rawRadiusPx / minDim).clamp(0.10, 0.45);
    final radiusPx = normalizedRadius * minDim;

    // 3. Head tilt in degrees (ML Kit headEulerAngleZ is already in degrees).
    final tiltDeg = landmarks.rollAngle.clamp(-45.0, 45.0);
    final tiltRad = tiltDeg * math.pi / 180.0;

    // Project landmark vertical offset onto the head's tilted centerline axis.
    double localY(Offset pt) {
      final dx = pt.dx - eyeMid.dx;
      final dy = pt.dy - eyeMid.dy;
      return -dx * math.sin(tiltRad) + dy * math.cos(tiltRad);
    }

    final eyeLineFactor = (localY(eyeMid) / radiusPx).clamp(0.05, 0.45);
    final noseLineFactor = (localY(noseBase) / radiusPx).clamp(0.35, 0.95);
    final chinLineFactor = (localY(chin) / radiusPx).clamp(0.95, 1.80);

    // 4. Jaw half-width relative to cranial radius (from cheek/box width).
    final cheekHalfWidth = boxWidthCanvas > 1.0
        ? boxWidthCanvas * 0.42
        : radiusPx * 0.78;
    final jawWidthFactor = (cheekHalfWidth / radiusPx).clamp(0.45, 1.05);

    return LoomisGuide(
      centerX: centerX,
      centerY: centerY,
      radius: normalizedRadius,
      tiltDeg: tiltDeg,
      eyeLineFactor: eyeLineFactor,
      noseLineFactor: noseLineFactor,
      chinLineFactor: chinLineFactor,
      jawWidthFactor: jawWidthFactor,
    );
  }
}
