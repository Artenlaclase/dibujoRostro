import '../../catalog/domain/face_reference.dart';
import 'face_image_resolver.dart';

FaceImageResolver createFaceImageResolver() => _WebFaceImageResolver();

/// Web stub: native ML Kit face detection is unsupported on Web.
class _WebFaceImageResolver implements FaceImageResolver {
  @override
  Future<ResolvedFaceImage?> resolve(FaceReference face) async => null;
}
