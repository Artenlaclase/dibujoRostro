import 'dart:ui' show Offset, Rect;

/// Controlled failure categories for on-device face landmark detection.
enum FaceDetectionErrorCode {
  unsupportedPlatform,
  noFaceDetected,
  missingLandmarks,
  processingFailed,
}

/// Controlled exception thrown by `FaceLandmarkDetector`.
class FaceDetectionException implements Exception {
  const FaceDetectionException({
    required this.code,
    required this.message,
  });

  const FaceDetectionException.unsupportedPlatform()
    : code = FaceDetectionErrorCode.unsupportedPlatform,
      message =
          'El auto-ajuste facial solo está disponible en Android e iOS.';

  const FaceDetectionException.noFaceDetected()
    : code = FaceDetectionErrorCode.noFaceDetected,
      message = 'No se detectó ningún rostro en la imagen.';

  const FaceDetectionException.missingLandmarks()
    : code = FaceDetectionErrorCode.missingLandmarks,
      message =
          'No se pudieron detectar los puntos clave mínimos (ojos y nariz).';

  final FaceDetectionErrorCode code;
  final String message;

  @override
  String toString() => 'FaceDetectionException($code): $message';
}

/// Key anatomical face landmarks in original image pixel coordinates, used to
/// auto-fit the Loomis guide.
class DetectedFaceLandmarks {
  const DetectedFaceLandmarks({
    required this.boundingBox,
    required this.leftEye,
    required this.rightEye,
    required this.noseBase,
    required this.chin,
    required this.rollAngle,
    this.leftEar,
    this.rightEar,
  });

  /// Parses a normalized ML Kit face payload into [DetectedFaceLandmarks].
  ///
  /// Expected keys:
  /// - `rect`: `{left, top, right, bottom}` (num)
  /// - `landmarks`: `{leftEye, rightEye, noseBase, leftEar?, rightEar?}` where
  ///   each landmark is `{x, y}` (num)
  /// - `contours`: `{face?: [{x, y}, ...]}` (optional; lowest point is used
  ///   as [chin], falling back to `boundingBox.bottomCenter`)
  /// - `headEulerAngleZ`: optional roll angle in degrees (defaults to `0.0`)
  factory DetectedFaceLandmarks.fromMlKitJson(Map<String, dynamic> json) {
    final rectMap = _asMap(json['rect']);
    if (rectMap == null) {
      throw const FaceDetectionException(
        code: FaceDetectionErrorCode.missingLandmarks,
        message: 'Falta el rectángulo delimitador del rostro.',
      );
    }

    final boundingBox = Rect.fromLTRB(
      _asDouble(rectMap['left']) ?? 0,
      _asDouble(rectMap['top']) ?? 0,
      _asDouble(rectMap['right']) ?? 0,
      _asDouble(rectMap['bottom']) ?? 0,
    );

    final landmarks = _asMap(json['landmarks']) ?? const <String, dynamic>{};
    final leftEye = _parseOffset(landmarks['leftEye']);
    final rightEye = _parseOffset(landmarks['rightEye']);
    final noseBase = _parseOffset(landmarks['noseBase']);

    if (leftEye == null || rightEye == null || noseBase == null) {
      throw const FaceDetectionException.missingLandmarks();
    }

    final leftEar = _parseOffset(landmarks['leftEar']);
    final rightEar = _parseOffset(landmarks['rightEar']);

    final contours = _asMap(json['contours']);
    final chin =
        _extractChinFromFaceContour(contours?['face']) ??
        Offset(boundingBox.center.dx, boundingBox.bottom);

    final rollAngle = _asDouble(json['headEulerAngleZ']) ?? 0.0;

    return DetectedFaceLandmarks(
      boundingBox: boundingBox,
      leftEye: leftEye,
      rightEye: rightEye,
      noseBase: noseBase,
      chin: chin,
      leftEar: leftEar,
      rightEar: rightEar,
      rollAngle: rollAngle,
    );
  }

  /// Bounding box of the detected face in original image pixels.
  final Rect boundingBox;

  final Offset leftEye;
  final Offset rightEye;
  final Offset noseBase;
  final Offset chin;
  final Offset? leftEar;
  final Offset? rightEar;

  /// Head roll/tilt angle in degrees (matching ML Kit `headEulerAngleZ`).
  final double rollAngle;

  @override
  bool operator ==(Object other) =>
      other is DetectedFaceLandmarks &&
      other.boundingBox == boundingBox &&
      other.leftEye == leftEye &&
      other.rightEye == rightEye &&
      other.noseBase == noseBase &&
      other.chin == chin &&
      other.leftEar == leftEar &&
      other.rightEar == rightEar &&
      other.rollAngle == rollAngle;

  @override
  int get hashCode => Object.hash(
    boundingBox,
    leftEye,
    rightEye,
    noseBase,
    chin,
    leftEar,
    rightEar,
    rollAngle,
  );

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }

  static double? _asDouble(Object? value) =>
      value is num ? value.toDouble() : null;

  static Offset? _parseOffset(Object? value) {
    final map = _asMap(value);
    if (map == null) {
      return null;
    }
    final x = _asDouble(map['x']);
    final y = _asDouble(map['y']);
    if (x == null || y == null) {
      return null;
    }
    return Offset(x, y);
  }

  static Offset? _extractChinFromFaceContour(Object? contourRaw) {
    if (contourRaw is! List || contourRaw.isEmpty) {
      return null;
    }
    Offset? lowest;
    for (final entry in contourRaw) {
      final pt = _parseOffset(entry);
      if (pt == null) {
        continue;
      }
      if (lowest == null || pt.dy > lowest.dy) {
        lowest = pt;
      }
    }
    return lowest;
  }
}
