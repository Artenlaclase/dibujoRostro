import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../domain/detected_face_landmarks.dart';
import 'face_landmark_detector.dart';

FaceLandmarkDetector createFaceLandmarkDetector() => _MlKitFaceLandmarkDetector();

class _MlKitFaceLandmarkDetector implements FaceLandmarkDetector {
  FaceDetector? _detector;

  @override
  bool get isSupported => Platform.isAndroid || Platform.isIOS;

  FaceDetector _ensureDetector() => _detector ??= FaceDetector(
    options: FaceDetectorOptions(
      enableLandmarks: true,
      enableContours: true,
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  @override
  Future<DetectedFaceLandmarks> detectFromFile(XFile imageFile) async {
    if (!isSupported) {
      throw const FaceDetectionException.unsupportedPlatform();
    }
    try {
      final inputImage = InputImage.fromFilePath(imageFile.path);
      final faces = await _ensureDetector().processImage(inputImage);
      if (faces.isEmpty) {
        throw const FaceDetectionException.noFaceDetected();
      }
      final primary = _selectLargestFace(faces);
      return DetectedFaceLandmarks.fromMlKitJson(_faceToMap(primary));
    } on FaceDetectionException {
      rethrow;
    } on Object catch (error) {
      throw FaceDetectionException(
        code: FaceDetectionErrorCode.processingFailed,
        message: 'Error al analizar el rostro: $error',
      );
    }
  }

  @override
  Future<void> dispose() async {
    await _detector?.close();
    _detector = null;
  }

  Face _selectLargestFace(List<Face> faces) {
    var best = faces.first;
    var bestArea = best.boundingBox.width * best.boundingBox.height;
    for (var i = 1; i < faces.length; i++) {
      final candidate = faces[i];
      final area = candidate.boundingBox.width * candidate.boundingBox.height;
      if (area > bestArea) {
        best = candidate;
        bestArea = area;
      }
    }
    return best;
  }

  Map<String, dynamic> _faceToMap(Face face) {
    Map<String, double>? landmarkPoint(FaceLandmarkType type) {
      final pos = face.landmarks[type]?.position;
      if (pos == null) {
        return null;
      }
      return {'x': pos.x.toDouble(), 'y': pos.y.toDouble()};
    }

    final faceContourPoints = face.contours[FaceContourType.face]?.points
        .map((p) => {'x': p.x.toDouble(), 'y': p.y.toDouble()})
        .toList(growable: false);

    return {
      'rect': {
        'left': face.boundingBox.left,
        'top': face.boundingBox.top,
        'right': face.boundingBox.right,
        'bottom': face.boundingBox.bottom,
      },
      'landmarks': {
        'leftEye': landmarkPoint(FaceLandmarkType.leftEye),
        'rightEye': landmarkPoint(FaceLandmarkType.rightEye),
        'noseBase': landmarkPoint(FaceLandmarkType.noseBase),
        'leftEar': landmarkPoint(FaceLandmarkType.leftEar),
        'rightEar': landmarkPoint(FaceLandmarkType.rightEar),
      },
      'contours': {
        'face': faceContourPoints,
      },
      'headEulerAngleZ': face.headEulerAngleZ ?? 0.0,
    };
  }
}
