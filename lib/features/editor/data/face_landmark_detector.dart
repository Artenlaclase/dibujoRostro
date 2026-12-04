import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/detected_face_landmarks.dart';
import 'face_landmark_detector_web.dart'
    if (dart.library.io) 'face_landmark_detector_io.dart'
    as impl;

part 'face_landmark_detector.g.dart';

/// Service contract for detecting facial landmarks on an image file so the
/// Loomis guide can be auto-fitted.
abstract interface class FaceLandmarkDetector {
  /// Whether native face detection is supported on the current platform.
  bool get isSupported;

  /// Detects the primary face landmarks in [imageFile].
  ///
  /// Throws [FaceDetectionException] when the platform is unsupported, no face
  /// is found, or required landmarks are missing.
  Future<DetectedFaceLandmarks> detectFromFile(XFile imageFile);

  /// Releases underlying native ML resources.
  Future<void> dispose();
}

@Riverpod(keepAlive: true)
FaceLandmarkDetector faceLandmarkDetector(Ref ref) {
  final detector = impl.createFaceLandmarkDetector();
  ref.onDispose(() {
    unawaited(detector.dispose());
  });
  return detector;
}
