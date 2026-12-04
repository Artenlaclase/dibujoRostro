import 'dart:convert';
import 'dart:typed_data';

import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';

import '../domain/practice.dart';
import '../domain/practice_repository.dart';
import 'practice_image_store.dart';

/// [PracticeRepository] backed by Hive CE metadata (`metadata` box with
/// `practice:` prefix) and a platform-specific [PracticeImageStore].
class PracticeRepositoryImpl implements PracticeRepository {
  PracticeRepositoryImpl({
    required Box<String> metadataBox,
    required PracticeImageStore imageStore,
    Uuid? uuid,
  }) : _metadataBox = metadataBox,
       _imageStore = imageStore,
       _uuid = uuid ?? const Uuid();

  static const String _keyPrefix = 'practice:';

  final Box<String> _metadataBox;
  final PracticeImageStore _imageStore;
  final Uuid _uuid;

  @override
  List<Practice> getAll() {
    final practices = <Practice>[];
    for (final key in _metadataBox.keys) {
      if (key is! String || !key.startsWith(_keyPrefix)) {
        continue;
      }
      final raw = _metadataBox.get(key);
      if (raw == null) {
        continue;
      }
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        practices.add(Practice.fromJson(decoded));
      } on Object {
        // Ignore malformed entries rather than crashing the gallery.
      }
    }
    practices.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<Practice>.unmodifiable(practices);
  }

  @override
  Future<Practice> savePractice({
    required Uint8List pngBytes,
    required String faceLabel,
    DateTime? createdAt,
  }) async {
    final id = 'practice-${_uuid.v4()}';
    final location = await _imageStore.savePng(id: id, bytes: pngBytes);
    final practice = Practice(
      id: id,
      faceLabel: faceLabel.trim().isEmpty ? 'Práctica Loomis' : faceLabel.trim(),
      createdAt: createdAt ?? DateTime.now(),
      imagePath: location,
    );
    await _metadataBox.put(
      '$_keyPrefix$id',
      jsonEncode(practice.toJson()),
    );
    return practice;
  }

  @override
  Future<Uint8List?> loadPracticeImage(Practice practice) =>
      _imageStore.loadPng(practice.imagePath);

  @override
  Future<void> deletePractice(String id) async {
    final key = '$_keyPrefix$id';
    final raw = _metadataBox.get(key);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final practice = Practice.fromJson(decoded);
        await _imageStore.deletePng(practice.imagePath);
      } on Object {
        // Proceed with metadata cleanup even if file removal fails.
      }
    }
    await _metadataBox.delete(key);
  }
}
