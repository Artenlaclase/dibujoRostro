import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'face_angle.dart';
import 'face_category.dart';
import 'face_filter.dart';
import 'face_reference.dart';
import 'face_repository.dart';

part 'catalog_providers.g.dart';

/// Repository provider; overridden in `main()` (and in tests).
@Riverpod(keepAlive: true)
FaceRepository faceRepository(Ref ref) => throw UnimplementedError(
  'faceRepositoryProvider must be overridden in ProviderScope',
);

/// Holds the full list of faces (user uploads + seed) and exposes mutations.
@Riverpod(keepAlive: true)
class CatalogFaces extends _$CatalogFaces {
  @override
  List<FaceReference> build() {
    final repository = ref.watch(faceRepositoryProvider);
    return repository.getAll();
  }

  /// Persists [face] and refreshes the catalog list.
  Future<void> addUserFace(FaceReference face) async {
    final repository = ref.read(faceRepositoryProvider);
    await repository.addUserFace(face);
    state = repository.getAll();
  }

  /// Deletes a user-uploaded face by [id] and refreshes the catalog list.
  Future<void> deleteUserFace(String id) async {
    final repository = ref.read(faceRepositoryProvider);
    await repository.deleteUserFace(id);
    state = repository.getAll();
  }
}

/// Active category and angle filters for the catalog grid.
@riverpod
class CatalogFilter extends _$CatalogFilter {
  @override
  FaceFilter build() => const FaceFilter();

  void setCategory(FaceCategory? category) {
    state = state.copyWith(category: category);
  }

  void setAngle(FaceAngle? angle) {
    state = state.copyWith(angle: angle);
  }

  void clear() {
    state = const FaceFilter();
  }
}

/// Faces matching the current [CatalogFilter].
@riverpod
List<FaceReference> filteredCatalogFaces(Ref ref) {
  final faces = ref.watch(catalogFacesProvider);
  final filter = ref.watch(catalogFilterProvider);
  if (!filter.hasActiveFilters) {
    return faces;
  }
  return faces.where(filter.matches).toList(growable: false);
}

/// Looks up a single face by [faceId] from the catalog.
@riverpod
FaceReference? faceById(Ref ref, String faceId) {
  final faces = ref.watch(catalogFacesProvider);
  for (final face in faces) {
    if (face.id == faceId) {
      return face;
    }
  }
  return null;
}
