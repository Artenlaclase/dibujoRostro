import 'dart:typed_data';

import 'package:atelier_loomis/app.dart';
import 'package:atelier_loomis/core/storage/local_photo_store.dart';
import 'package:atelier_loomis/core/storage/storage_providers.dart';
import 'package:atelier_loomis/features/catalog/domain/catalog_providers.dart';
import 'package:atelier_loomis/features/catalog/domain/face_angle.dart';
import 'package:atelier_loomis/features/catalog/domain/face_category.dart';
import 'package:atelier_loomis/features/catalog/domain/face_reference.dart';
import 'package:atelier_loomis/features/catalog/domain/face_repository.dart';
import 'package:atelier_loomis/features/upload/data/photo_upload_service_impl.dart';
import 'package:atelier_loomis/features/upload/domain/photo_upload_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemoryFaceRepository implements FaceRepository {
  _InMemoryFaceRepository(List<FaceReference> initial)
    : _faces = List<FaceReference>.from(initial);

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

class _InMemoryPhotoStore implements LocalPhotoStore {
  final Map<String, Uint8List> _store = {};

  @override
  Future<String> savePhoto({
    required String id,
    required Uint8List bytes,
  }) async {
    _store[id] = bytes;
    return id;
  }

  @override
  Future<Uint8List?> loadPhoto(String location) async => _store[location];

  @override
  Future<void> deletePhoto(String location) async {
    _store.remove(location);
  }
}

class _FakeUploadService implements PhotoUploadService {
  @override
  Future<PickedPhoto?> pickFromGallery() async => PickedPhoto(
    bytes: Uint8List.fromList([1, 2, 3]),
    suggestedLabel: 'Mi estudio',
  );

  @override
  Future<FaceReference> saveCompressedPhoto({
    required PickedPhoto photo,
    required FaceCategory category,
    required FaceAngle angle,
    required String label,
  }) async => FaceReference(
    id: 'user-uploaded-1',
    category: category,
    angle: angle,
    label: label.trim().isEmpty ? 'Mi foto' : label.trim(),
    isUserUploaded: true,
  );
}

void main() {
  final testFaces = [
    const FaceReference(
      id: 'w-frontal',
      category: FaceCategory.woman,
      angle: FaceAngle.frontal,
      label: 'Mujer frontal',
    ),
    const FaceReference(
      id: 'm-34',
      category: FaceCategory.man,
      angle: FaceAngle.threeQuarter,
      label: 'Hombre 3/4',
    ),
    const FaceReference(
      id: 'c-profile',
      category: FaceCategory.child,
      angle: FaceAngle.profile,
      label: 'Niño perfil',
    ),
  ];

  Future<void> pumpCatalog(
    WidgetTester tester, {
    PhotoUploadService? uploadService,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = _InMemoryFaceRepository(testFaces);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          localPhotoStoreProvider.overrideWithValue(_InMemoryPhotoStore()),
          faceRepositoryProvider.overrideWithValue(repo),
          if (uploadService != null)
            photoUploadServiceProvider.overrideWithValue(uploadService),
        ],
        child: const AtelierApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('filters catalog grid by category and angle chips', (
    tester,
  ) async {
    await pumpCatalog(tester);

    expect(find.byKey(const Key('face-card-w-frontal')), findsOneWidget);
    expect(find.byKey(const Key('face-card-m-34')), findsOneWidget);
    expect(find.byKey(const Key('face-card-c-profile')), findsOneWidget);

    // Filter by category: Woman
    await tester.tap(find.byKey(const Key('filter-category-woman')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('face-card-w-frontal')), findsOneWidget);
    expect(find.byKey(const Key('face-card-m-34')), findsNothing);
    expect(find.byKey(const Key('face-card-c-profile')), findsNothing);

    // Combine with non-matching angle: Profile -> empty state
    await tester.tap(find.byKey(const Key('filter-angle-profile')));
    await tester.pumpAndSettle();

    expect(find.text('No hay rostros con estos filtros'), findsOneWidget);

    // Clear filters -> all faces back
    await tester.tap(find.byKey(const Key('empty-clear-filters')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('face-card-w-frontal')), findsOneWidget);
    expect(find.byKey(const Key('face-card-m-34')), findsOneWidget);
    expect(find.byKey(const Key('face-card-c-profile')), findsOneWidget);
  });

  testWidgets('uploads a user photo and displays it in the catalog', (
    tester,
  ) async {
    await pumpCatalog(tester, uploadService: _FakeUploadService());

    await tester.tap(find.byKey(const Key('upload-face-fab')));
    await tester.pumpAndSettle();

    expect(find.text('Detalles de la foto'), findsOneWidget);

    await tester.tap(find.byKey(const Key('confirm-upload-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('face-card-user-uploaded-1')), findsOneWidget);
    expect(find.text('Mi estudio'), findsOneWidget);
  });
}
