import 'package:freezed_annotation/freezed_annotation.dart';

import 'face_angle.dart';
import 'face_category.dart';

part 'face_reference.freezed.dart';
part 'face_reference.g.dart';

/// Immutable reference face item shown in the catalog and opened in the editor.
@freezed
abstract class FaceReference with _$FaceReference {
  const factory FaceReference({
    required String id,
    required FaceCategory category,
    required FaceAngle angle,
    required String label,
    String? imageUrl,
    String? localPath,
    @Default(false) bool isUserUploaded,
  }) = _FaceReference;

  factory FaceReference.fromJson(Map<String, dynamic> json) =>
      _$FaceReferenceFromJson(json);
}
