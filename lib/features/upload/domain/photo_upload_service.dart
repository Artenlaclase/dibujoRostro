import 'dart:typed_data';

import '../../catalog/domain/face_angle.dart';
import '../../catalog/domain/face_category.dart';
import '../../catalog/domain/face_reference.dart';

/// Selected raw image data before compression and persistence.
class PickedPhoto {
  const PickedPhoto({
    required this.bytes,
    required this.suggestedLabel,
  });

  final Uint8List bytes;
  final String suggestedLabel;
}

/// Contract for picking, compressing, and storing a user photo.
abstract interface class PhotoUploadService {
  /// Opens the platform gallery/file picker and returns the selected photo,
  /// or `null` if the user cancelled.
  Future<PickedPhoto?> pickFromGallery();

  /// Compresses [photo] (max 1280 px, ~80% JPEG quality), persists the bytes
  /// locally, and returns a [FaceReference] ready to be added to the catalog.
  Future<FaceReference> saveCompressedPhoto({
    required PickedPhoto photo,
    required FaceCategory category,
    required FaceAngle angle,
    required String label,
  });
}
