import 'dart:typed_data';

import 'package:hive_ce/hive.dart';

import 'local_photo_store.dart';
import 'storage_providers.dart';

/// Creates an IndexedDB/Hive-backed [LocalPhotoStore] for Web.
Future<LocalPhotoStore> createLocalPhotoStore() async {
  final box = await Hive.openBox<Uint8List>(HiveBoxes.userPhotos);
  return _WebLocalPhotoStore(box);
}

class _WebLocalPhotoStore implements LocalPhotoStore {
  _WebLocalPhotoStore(this._box);

  final Box<Uint8List> _box;

  @override
  Future<String> savePhoto({
    required String id,
    required Uint8List bytes,
  }) async {
    await _box.put(id, bytes);
    return id;
  }

  @override
  Future<Uint8List?> loadPhoto(String location) async => _box.get(location);

  @override
  Future<void> deletePhoto(String location) async {
    await _box.delete(location);
  }
}
