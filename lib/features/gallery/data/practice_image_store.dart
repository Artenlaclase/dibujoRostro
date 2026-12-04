import 'dart:typed_data';

export 'practice_image_store_web.dart'
    if (dart.library.io) 'practice_image_store_io.dart';

/// Platform-specific binary store for exported practice PNGs.
abstract interface class PracticeImageStore {
  Future<String> savePng({required String id, required Uint8List bytes});

  Future<Uint8List?> loadPng(String location);

  Future<void> deletePng(String location);
}
