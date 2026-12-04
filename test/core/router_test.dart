import 'dart:typed_data';

import 'package:atelier_loomis/app.dart';
import 'package:atelier_loomis/core/storage/local_photo_store.dart';
import 'package:atelier_loomis/core/storage/storage_providers.dart';
import 'package:atelier_loomis/features/catalog/domain/catalog_providers.dart';
import 'package:atelier_loomis/features/catalog/domain/face_angle.dart';
import 'package:atelier_loomis/features/catalog/domain/face_category.dart';
import 'package:atelier_loomis/features/catalog/domain/face_reference.dart';
import 'package:atelier_loomis/features/catalog/domain/face_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeFaceRepository implements FaceRepository {
  _FakeFaceRepository(this._faces);

  final List<FaceReference> _faces;

  @override
  List<FaceReference> getAll() => List<FaceReference>.unmodifiable(_faces);

  @override
  FaceReference? getById(String id) {
    for (final face in _faces) {
      if (face.id == id) {
        return face;
      }
    }
    return null;
  }

  @override
  Future<void> addUserFace(FaceReference face) async {
    _faces.insert(0, face);
  }

  @override
  Future<void> deleteUserFace(String id) async {
    _faces.removeWhere((f) => f.id == id);
  }
}

class _FakePhotoStore implements LocalPhotoStore {
  final Map<String, Uint8List> _data = {};

  @override
  Future<String> savePhoto({
    required String id,
    required Uint8List bytes,
  }) async {
    _data[id] = bytes;
    return id;
  }

  @override
  Future<Uint8List?> loadPhoto(String location) async => _data[location];

  @override
  Future<void> deletePhoto(String location) async {
    _data.remove(location);
  }
}

void main() {
  testWidgets('navigates from catalog card to editor and back', (tester) async {
    SharedPreferences.setMockInitialValues({'editor_onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();
    final repo = _FakeFaceRepository([
      const FaceReference(
        id: 'demo-1',
        category: FaceCategory.woman,
        angle: FaceAngle.frontal,
        label: 'Retrato demo',
      ),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          localPhotoStoreProvider.overrideWithValue(_FakePhotoStore()),
          faceRepositoryProvider.overrideWithValue(repo),
        ],
        child: const AtelierApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Atelier Loomis'), findsOneWidget);
    expect(find.byKey(const Key('face-card-demo-1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('face-card-demo-1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('loomis-guide-paint')), findsOneWidget);
    expect(find.text('Retrato demo'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('face-card-demo-1')), findsOneWidget);
  });
}
