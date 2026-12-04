import 'dart:typed_data';

import 'practice.dart';

/// Maximum PNG size stored in Web IndexedDB/Hive (~1 MB) to avoid quota bloat.
const int kMaxWebPracticeBytes = 1024 * 1024;

/// Thrown when a practice image exceeds platform storage limits (e.g. > 1 MB
/// on Web IndexedDB).
class PracticeStorageLimitException implements Exception {
  const PracticeStorageLimitException(this.message);

  final String message;

  @override
  String toString() => 'PracticeStorageLimitException: $message';
}

/// Contract for persisting and querying exported practice compositions.
abstract interface class PracticeRepository {
  /// Returns all saved practices ordered from newest to oldest.
  List<Practice> getAll();

  /// Persists [pngBytes] and metadata for a newly exported practice.
  Future<Practice> savePractice({
    required Uint8List pngBytes,
    required String faceLabel,
    DateTime? createdAt,
  });

  /// Loads the PNG bytes for [practice], or returns `null` if unavailable.
  Future<Uint8List?> loadPracticeImage(Practice practice);

  /// Deletes both the stored image and metadata for [id].
  Future<void> deletePractice(String id);
}
