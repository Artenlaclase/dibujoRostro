import 'face_reference.dart';

/// Contract for reading seed + user-uploaded faces and managing local uploads.
abstract interface class FaceRepository {
  /// Returns all available faces (user-uploaded first, then seed faces).
  List<FaceReference> getAll();

  /// Returns the face matching [id], or `null` if not found.
  FaceReference? getById(String id);

  /// Persists a user-uploaded [face] metadata entry.
  Future<void> addUserFace(FaceReference face);

  /// Removes a user-uploaded face metadata entry by [id].
  Future<void> deleteUserFace(String id);
}
