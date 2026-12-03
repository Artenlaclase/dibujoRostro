import 'dart:convert';

import 'package:hive_ce/hive.dart';

import '../domain/face_reference.dart';
import '../domain/face_repository.dart';
import 'seed_faces.dart';

/// [FaceRepository] backed by an in-memory seed list plus a Hive metadata box
/// for user-uploaded faces.
class FaceRepositoryImpl implements FaceRepository {
  FaceRepositoryImpl({
    required Box<String> metadataBox,
    List<FaceReference>? seeds,
  }) : _metadataBox = metadataBox,
       _seeds = seeds ?? seedFaces;

  static const String _keyPrefix = 'face:';

  final Box<String> _metadataBox;
  final List<FaceReference> _seeds;

  @override
  List<FaceReference> getAll() {
    final userFaces = <FaceReference>[];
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
        userFaces.add(FaceReference.fromJson(decoded));
      } on Object {
        // Ignore malformed entries rather than crashing the catalog.
      }
    }
    return <FaceReference>[...userFaces.reversed, ..._seeds];
  }

  @override
  FaceReference? getById(String id) {
    final raw = _metadataBox.get('$_keyPrefix$id');
    if (raw != null) {
      try {
        return FaceReference.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      } on Object {
        // Fall through to seeds.
      }
    }
    for (final seed in _seeds) {
      if (seed.id == id) {
        return seed;
      }
    }
    return null;
  }

  @override
  Future<void> addUserFace(FaceReference face) async {
    final normalized = face.copyWith(isUserUploaded: true);
    await _metadataBox.put(
      '$_keyPrefix${normalized.id}',
      jsonEncode(normalized.toJson()),
    );
  }

  @override
  Future<void> deleteUserFace(String id) async {
    await _metadataBox.delete('$_keyPrefix$id');
  }
}
