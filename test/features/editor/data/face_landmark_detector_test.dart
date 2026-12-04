import 'dart:ui' show Offset, Rect;

import 'package:atelier_loomis/features/editor/data/face_landmark_detector.dart';
import 'package:atelier_loomis/features/editor/domain/detected_face_landmarks.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DetectedFaceLandmarks.fromMlKitJson', () {
    test('parses complete ML Kit face payload including contour chin and ears', () {
      final mlKitPayload = <String, dynamic>{
        'rect': {'left': 100, 'top': 80, 'right': 340, 'bottom': 380},
        'landmarks': {
          'leftEye': {'x': 170, 'y': 190},
          'rightEye': {'x': 270, 'y': 195},
          'noseBase': {'x': 222, 'y': 255},
          'leftEar': {'x': 112, 'y': 215},
          'rightEar': {'x': 330, 'y': 220},
        },
        'contours': {
          'face': [
            {'x': 120, 'y': 140},
            {'x': 160, 'y': 330},
            {'x': 220, 'y': 372},
            {'x': 280, 'y': 332},
            {'x': 320, 'y': 145},
          ],
        },
        'headEulerAngleZ': -6.5,
      };

      final parsed = DetectedFaceLandmarks.fromMlKitJson(mlKitPayload);

      expect(parsed.boundingBox, const Rect.fromLTRB(100, 80, 340, 380));
      expect(parsed.leftEye, const Offset(170, 190));
      expect(parsed.rightEye, const Offset(270, 195));
      expect(parsed.noseBase, const Offset(222, 255));
      expect(parsed.chin, const Offset(220, 372));
      expect(parsed.leftEar, const Offset(112, 215));
      expect(parsed.rightEar, const Offset(330, 220));
      expect(parsed.rollAngle, closeTo(-6.5, 1e-6));
    });

    test('falls back to boundingBox bottomCenter when face contour is absent', () {
      final payload = <String, dynamic>{
        'rect': {'left': 50, 'top': 40, 'right': 250, 'bottom': 300},
        'landmarks': {
          'leftEye': {'x': 110, 'y': 130},
          'rightEye': {'x': 190, 'y': 130},
          'noseBase': {'x': 150, 'y': 190},
        },
      };

      final parsed = DetectedFaceLandmarks.fromMlKitJson(payload);

      expect(parsed.chin, const Offset(150, 300));
      expect(parsed.leftEar, isNull);
      expect(parsed.rightEar, isNull);
      expect(parsed.rollAngle, 0.0);
    });

    test('throws controlled FaceDetectionException when required landmarks are missing', () {
      final incomplete = <String, dynamic>{
        'rect': {'left': 0, 'top': 0, 'right': 100, 'bottom': 100},
        'landmarks': {
          'leftEye': {'x': 30, 'y': 40},
        },
      };

      expect(
        () => DetectedFaceLandmarks.fromMlKitJson(incomplete),
        throwsA(
          isA<FaceDetectionException>().having(
            (e) => e.code,
            'code',
            FaceDetectionErrorCode.missingLandmarks,
          ),
        ),
      );
    });
  });

  group('faceLandmarkDetectorProvider', () {
    test('instantiates cleanly and returns controlled unsupported error on desktop VM', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final detector = container.read(faceLandmarkDetectorProvider);
      expect(detector.isSupported, isFalse);

      await expectLater(
        detector.detectFromFile(XFile('nonexistent.jpg')),
        throwsA(
          isA<FaceDetectionException>().having(
            (e) => e.code,
            'code',
            FaceDetectionErrorCode.unsupportedPlatform,
          ),
        ),
      );
    });
  });
}
