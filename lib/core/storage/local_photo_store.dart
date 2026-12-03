import 'dart:typed_data';

export 'local_photo_store_factory_web.dart'
    if (dart.library.io) 'local_photo_store_factory_io.dart';

/// Platform-agnostic local storage for compressed user-uploaded photos.
///
/// On mobile/desktop (IO), bytes are stored as JPEG files under the app
/// documents directory. On Web, bytes are persisted in a Hive box (IndexedDB).
abstract interface class LocalPhotoStore {
  /// Persists [bytes] for the given [id] and returns an opaque storage
  /// location string to be saved in `FaceReference.localPath`.
  Future<String> savePhoto({
    required String id,
    required Uint8List bytes,
  });

  /// Loads previously saved bytes from [location], or returns `null` if not
  /// found.
  Future<Uint8List?> loadPhoto(String location);

  /// Deletes the stored photo at [location] if it exists.
  Future<void> deletePhoto(String location);
}
