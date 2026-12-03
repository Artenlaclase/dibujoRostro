import 'dart:io';

import 'package:atelier_loomis/features/catalog/data/face_repository_impl.dart';
import 'package:atelier_loomis/features/catalog/domain/face_angle.dart';
import 'package:atelier_loomis/features/catalog/domain/face_category.dart';
import 'package:atelier_loomis/features/catalog/domain/face_reference.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('atelier_hive_test_');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('persists user-uploaded faces across box reopen', () async {
    const seed = FaceReference(
      id: 'seed-1',
      category: FaceCategory.woman,
      angle: FaceAngle.frontal,
      label: 'Seed',
    );
    const uploaded = FaceReference(
      id: 'user-1',
      category: FaceCategory.man,
      angle: FaceAngle.threeQuarter,
      label: 'Mi retrato',
      localPath: '/local/user-1.jpg',
      isUserUploaded: true,
    );

    final box1 = await Hive.openBox<String>('metadata_test');
    final repo1 = FaceRepositoryImpl(metadataBox: box1, seeds: [seed]);

    expect(repo1.getAll(), equals([seed]));

    await repo1.addUserFace(uploaded);
    expect(repo1.getAll().first, equals(uploaded));
    expect(repo1.getById('user-1'), equals(uploaded));

    await box1.close();

    // Simulate app restart by reopening the same Hive box from disk.
    final box2 = await Hive.openBox<String>('metadata_test');
    final repo2 = FaceRepositoryImpl(metadataBox: box2, seeds: [seed]);

    final all = repo2.getAll();
    expect(all.length, 2);
    expect(all.first, equals(uploaded));
    expect(all.last, equals(seed));

    await repo2.deleteUserFace('user-1');
    expect(repo2.getAll(), equals([seed]));
  });
}
