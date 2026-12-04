import 'dart:typed_data';

import 'package:hive_ce/hive.dart';

import '../../../core/storage/storage_providers.dart';
import '../domain/practice_repository.dart';
import 'practice_image_store.dart';

/// Creates a Hive/IndexedDB-backed [PracticeImageStore] for Web, enforcing
/// the ~1 MB per-image storage limit.
Future<PracticeImageStore> createPracticeImageStore() async {
  final box = await Hive.openBox<Uint8List>(HiveBoxes.practices);
  return _WebPracticeImageStore(box);
}

class _WebPracticeImageStore implements PracticeImageStore {
  _WebPracticeImageStore(this._box);

  final Box<Uint8List> _box;

  @override
  Future<String> savePng({required String id, required Uint8List bytes}) async {
    if (bytes.lengthInBytes > kMaxWebPracticeBytes) {
      throw const PracticeStorageLimitException(
        'La imagen supera el límite de 1 MB para guardado en navegador.',
      );
    }
    await _box.put(id, bytes);
    return id;
  }

  @override
  Future<Uint8List?> loadPng(String location) async => _box.get(location);

  @override
  Future<void> deletePng(String location) async {
    await _box.delete(location);
  }
}
