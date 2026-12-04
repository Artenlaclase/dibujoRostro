import 'package:cross_file/cross_file.dart';

import '../domain/detected_face_landmarks.dart';
import 'face_landmark_detector.dart';

FaceLandmarkDetector createFaceLandmarkDetector() => _WebFaceLandmarkDetector();

/// Web fallback: `google_mlkit_face_detection` is Android/iOS only, so Web
/// exposes `isSupported == false` and returns a controlled exception if called.
class _WebFaceLandmarkDetector implements FaceLandmarkDetector {
  @override
  bool get isSupported => false;

  @override
  Future<DetectedFaceLandmarks> detectFromFile(XFile imageFile) async {
    throw const FaceDetectionException.unsupportedPlatform();
  }

  @override
  Future<void> dispose() async {}
}
