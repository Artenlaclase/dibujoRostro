import 'dart:io';
import 'dart:typed_data';

import 'package:atelier_loomis/features/gallery/data/practice_image_store.dart';
import 'package:atelier_loomis/features/gallery/data/practice_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

class _InMemoryPracticeImageStore implements PracticeImageStore {
  final Map<String, Uint8List> _files = {};

  @override
  Future<String> savePng({required String id, required Uint8List bytes}) async {
    _files[id] = bytes;
    return id;
  }

  @override
  Future<Uint8List?> loadPng(String location) async => _files[location];

  @override
  Future<void> deletePng(String location) async {
    _files.remove(location);
  }
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('atelier_gallery_test_');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('saves, orders newest-first, persists across box reopen, and deletes practices', () async {
    final store = _InMemoryPracticeImageStore();
    final box1 = await Hive.openBox<String>('gallery_metadata_test');
    final repo1 = PracticeRepositoryImpl(metadataBox: box1, imageStore: store);

    expect(repo1.getAll(), isEmpty);

    final olderBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1]);
    final newerBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 2]);

    final older = await repo1.savePractice(
      pngBytes: olderBytes,
      faceLabel: 'Retrato 1',
      createdAt: DateTime(2026, 12, 3, 10),
    );
    final newer = await repo1.savePractice(
      pngBytes: newerBytes,
      faceLabel: 'Retrato 2',
      createdAt: DateTime(2026, 12, 3, 12),
    );

    final list1 = repo1.getAll();
    expect(list1.length, 2);
    expect(list1.first.id, newer.id);
    expect(list1.last.id, older.id);
    expect(await repo1.loadPracticeImage(newer), equals(newerBytes));

    await box1.close();

    // Simulate app restart
    final box2 = await Hive.openBox<String>('gallery_metadata_test');
    final repo2 = PracticeRepositoryImpl(metadataBox: box2, imageStore: store);

    final restored = repo2.getAll();
    expect(restored.length, 2);
    expect(restored.first.faceLabel, 'Retrato 2');

    await repo2.deletePractice(newer.id);
    expect(repo2.getAll().length, 1);
    expect(repo2.getAll().first.id, older.id);
    expect(await repo2.loadPracticeImage(newer), isNull);
  });
}
