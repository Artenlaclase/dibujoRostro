import 'dart:ui' show Size;

import 'package:cross_file/cross_file.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../catalog/domain/face_reference.dart';
import 'face_image_resolver_web.dart'
    if (dart.library.io) 'face_image_resolver_io.dart'
    as impl;

part 'face_image_resolver.g.dart';

/// Resolved local image file + its native pixel dimensions, ready for
/// `FaceLandmarkDetector` and `LoomisAutoFitter`.
class ResolvedFaceImage {
  const ResolvedFaceImage({
    required this.file,
    required this.imageSize,
  });

  final XFile file;
  final Size imageSize;
}

/// Resolves a [FaceReference] (local upload or remote seed URL) into a local
/// [XFile] and its native pixel [Size].
abstract interface class FaceImageResolver {
  Future<ResolvedFaceImage?> resolve(FaceReference face);
}

@Riverpod(keepAlive: true)
FaceImageResolver faceImageResolver(Ref ref) => impl.createFaceImageResolver();
