import 'dart:ui' show Offset, Rect, Size;

import 'package:atelier_loomis/features/editor/domain/detected_face_landmarks.dart';
import 'package:atelier_loomis/features/editor/domain/loomis_auto_fitter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const fitter = LoomisAutoFitter();

  group('LoomisAutoFitter.mapPointToCanvas', () {
    test('scales without crop when aspect ratios match (1000x1000 -> 500x500)', () {
      const imageSize = Size(1000, 1000);
      const canvasSize = Size(500, 500);

      final mapped = LoomisAutoFitter.mapPointToCanvas(
        point: const Offset(500, 400),
        imageSize: imageSize,
        canvasSize: canvasSize,
      );

      expect(mapped.dx, closeTo(250.0, 1e-6));
      expect(mapped.dy, closeTo(200.0, 1e-6));
    });

    test('applies BoxFit.cover vertical crop offset (1000x1500 -> 500x500)', () {
      const imageSize = Size(1000, 1500);
      const canvasSize = Size(500, 500);

      // scale = max(500/1000, 500/1500) = 0.5
      // scaledHeight = 750 -> offsetY = (500 - 750) / 2 = -125
      final mappedCenter = LoomisAutoFitter.mapPointToCanvas(
        point: const Offset(500, 750),
        imageSize: imageSize,
        canvasSize: canvasSize,
      );
      expect(mappedCenter.dx, closeTo(250.0, 1e-6));
      expect(mappedCenter.dy, closeTo(250.0, 1e-6));

      final mappedUpper = LoomisAutoFitter.mapPointToCanvas(
        point: const Offset(400, 500),
        imageSize: imageSize,
        canvasSize: canvasSize,
      );
      expect(mappedUpper.dx, closeTo(200.0, 1e-6));
      expect(mappedUpper.dy, closeTo(125.0, 1e-6));
    });
  });

  group('LoomisAutoFitter.fit', () {
    test('fits a centered frontal face into coherent Loomis proportions', () {
      const imageSize = Size(600, 800);
      const canvasSize = Size(300, 400);

      const landmarks = DetectedFaceLandmarks(
        boundingBox: Rect.fromLTRB(170, 160, 430, 540),
        leftEye: Offset(240, 320),
        rightEye: Offset(360, 320),
        noseBase: Offset(300, 415),
        chin: Offset(300, 515),
        leftEar: Offset(165, 330),
        rightEar: Offset(435, 330),
        rollAngle: 0.0,
      );

      final guide = fitter.fit(
        landmarks: landmarks,
        imageSize: imageSize,
        canvasSize: canvasSize,
      );

      // Canvas scale = 0.5 -> eyes at (120,160) & (180,160) -> interocular = 60px
      // radiusPx = 60 * 1.6 = 96px -> normalized radius = 96 / 300 = 0.32
      expect(guide.centerX, closeTo(0.5, 1e-3));
      expect(guide.centerY, closeTo(0.4, 1e-3));
      expect(guide.radius, closeTo(0.32, 1e-3));
      expect(guide.tiltDeg, closeTo(0.0, 1e-6));
      expect(guide.eyeLineFactor, closeTo(0.0, 1e-3));
      expect(guide.noseLineFactor, inInclusiveRange(0.40, 0.65));
      expect(guide.chinLineFactor, inInclusiveRange(0.95, 1.30));
      expect(guide.jawWidthFactor, inInclusiveRange(0.50, 0.90));
    });

    test('propagates tilted head rollAngle (~15 deg) into tiltDeg', () {
      const imageSize = Size(600, 800);
      const canvasSize = Size(300, 400);

      const landmarks = DetectedFaceLandmarks(
        boundingBox: Rect.fromLTRB(170, 160, 430, 540),
        leftEye: Offset(245, 305),
        rightEye: Offset(355, 335),
        noseBase: Offset(280, 410),
        chin: Offset(255, 505),
        rollAngle: 15.0,
      );

      final guide = fitter.fit(
        landmarks: landmarks,
        imageSize: imageSize,
        canvasSize: canvasSize,
      );

      expect(guide.tiltDeg, closeTo(15.0, 1e-6));
      expect(guide.radius, inInclusiveRange(0.10, 0.45));
      expect(guide.noseLineFactor, inInclusiveRange(0.35, 0.95));
      expect(guide.chinLineFactor, inInclusiveRange(0.95, 1.80));
    });

    test('clamps extreme/erratic detections into safe renderable ranges', () {
      const imageSize = Size(600, 800);
      const canvasSize = Size(300, 400);

      const erratic = DetectedFaceLandmarks(
        boundingBox: Rect.fromLTRB(0, 0, 600, 800),
        leftEye: Offset(10, 10),
        rightEye: Offset(590, 10),
        noseBase: Offset(300, 790),
        chin: Offset(300, 1500),
        rollAngle: 85.0,
      );

      final guide = fitter.fit(
        landmarks: erratic,
        imageSize: imageSize,
        canvasSize: canvasSize,
      );

      expect(guide.centerX, inInclusiveRange(0.05, 0.95));
      expect(guide.centerY, inInclusiveRange(0.05, 0.95));
      expect(guide.radius, inInclusiveRange(0.10, 0.45));
      expect(guide.tiltDeg, closeTo(45.0, 1e-6));
      expect(guide.eyeLineFactor, inInclusiveRange(0.0, 0.45));
      expect(guide.noseLineFactor, inInclusiveRange(0.35, 0.95));
      expect(guide.chinLineFactor, inInclusiveRange(0.95, 1.80));
      expect(guide.jawWidthFactor, inInclusiveRange(0.45, 1.05));
    });
  });
}
