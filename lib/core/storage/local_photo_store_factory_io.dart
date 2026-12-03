import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'local_photo_store.dart';

/// Creates a file-system backed [LocalPhotoStore] for Android/iOS/Desktop.
Future<LocalPhotoStore> createLocalPhotoStore() async {
  final docsDir = await getApplicationDocumentsDirectory();
  final facesDir = Directory('${docsDir.path}${Platform.pathSeparator}user_faces');
  if (!facesDir.existsSync()) {
    await facesDir.create(recursive: true);
  }
  return _IoLocalPhotoStore(facesDir);
}

class _IoLocalPhotoStore implements LocalPhotoStore {
  _IoLocalPhotoStore(this._directory);

  final Directory _directory;

  @override
  Future<String> savePhoto({
    required String id,
    required Uint8List bytes,
  }) async {
    final file = File('${_directory.path}${Platform.pathSeparator}$id.jpg');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  @override
  Future<Uint8List?> loadPhoto(String location) async {
    final file = File(location);
    if (!file.existsSync()) {
      return null;
    }
    return file.readAsBytes();
  }

  @override
  Future<void> deletePhoto(String location) async {
    final file = File(location);
    if (file.existsSync()) {
      await file.delete();
    }
  }
}
