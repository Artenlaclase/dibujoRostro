import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'practice.dart';
import 'practice_repository.dart';

part 'gallery_providers.g.dart';

/// Repository provider; overridden in `main()` (and in tests).
@Riverpod(keepAlive: true)
PracticeRepository practiceRepository(Ref ref) => throw UnimplementedError(
  'practiceRepositoryProvider must be overridden in ProviderScope',
);

/// Holds the user's saved practice gallery ordered newest-first.
@Riverpod(keepAlive: true)
class PracticeList extends _$PracticeList {
  @override
  List<Practice> build() {
    final repo = ref.watch(practiceRepositoryProvider);
    return repo.getAll();
  }

  /// Saves a newly exported PNG into the gallery and refreshes state.
  Future<Practice> savePractice({
    required Uint8List pngBytes,
    required String faceLabel,
  }) async {
    final repo = ref.read(practiceRepositoryProvider);
    final saved = await repo.savePractice(
      pngBytes: pngBytes,
      faceLabel: faceLabel,
    );
    state = repo.getAll();
    return saved;
  }

  /// Removes a practice by [id] and refreshes state.
  Future<void> deletePractice(String id) async {
    final repo = ref.read(practiceRepositoryProvider);
    await repo.deletePractice(id);
    state = repo.getAll();
  }
}

/// Loads PNG bytes for a single [practice] thumbnail or full-screen view.
@riverpod
Future<Uint8List?> practiceImageBytes(Ref ref, Practice practice) {
  final repo = ref.watch(practiceRepositoryProvider);
  return repo.loadPracticeImage(practice);
}
