import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'practice_image_store.dart';

/// Creates a file-system backed [PracticeImageStore] under
/// `<appDocsDir>/practices/`.
Future<PracticeImageStore> createPracticeImageStore() async {
  final docsDir = await getApplicationDocumentsDirectory();
  final practicesDir = Directory(
    '${docsDir.path}${Platform.pathSeparator}practices',
  );
  if (!practicesDir.existsSync()) {
    await practicesDir.create(recursive: true);
  }
  return _IoPracticeImageStore(practicesDir);
}

class _IoPracticeImageStore implements PracticeImageStore {
  _IoPracticeImageStore(this._directory);

  final Directory _directory;

  @override
  Future<String> savePng({required String id, required Uint8List bytes}) async {
    final file = File('${_directory.path}${Platform.pathSeparator}$id.png');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  @override
  Future<Uint8List?> loadPng(String location) async {
    final file = File(location);
    if (!file.existsSync()) {
      return null;
    }
    return file.readAsBytes();
  }

  @override
  Future<void> deletePng(String location) async {
    final file = File(location);
    if (file.existsSync()) {
      await file.delete();
    }
  }
}
