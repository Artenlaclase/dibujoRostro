import 'dart:typed_data';

import 'package:hive_ce/hive.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'local_photo_store.dart';

part 'storage_providers.g.dart';

/// Names of the Hive boxes used by the app.
abstract final class HiveBoxes {
  /// JSON-encoded metadata (e.g. uploaded `FaceReference`s), keyed by id.
  static const metadata = 'metadata';

  /// Raw compressed JPEG bytes for user-uploaded photos on Web.
  static const userPhotos = 'user_photos';

  /// Raw exported PNG bytes for saved practices on Web.
  static const practices = 'user_practices';
}

/// Synchronous [SharedPreferences] instance.
///
/// Must be overridden in `main()` (and in tests) after async initialisation.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) => throw UnimplementedError(
  'sharedPreferencesProvider must be overridden in ProviderScope',
);

/// Opened Hive box holding JSON metadata.
///
/// Must be overridden in `main()` (and in tests) after `Hive.openBox`.
@Riverpod(keepAlive: true)
Box<String> metadataBox(Ref ref) => throw UnimplementedError(
  'metadataBoxProvider must be overridden in ProviderScope',
);

/// Platform-specific store for user-uploaded photo bytes.
///
/// Must be overridden in `main()` (and in tests).
@Riverpod(keepAlive: true)
LocalPhotoStore localPhotoStore(Ref ref) => throw UnimplementedError(
  'localPhotoStoreProvider must be overridden in ProviderScope',
);

/// Loads bytes for a locally stored photo at [location].
@riverpod
Future<Uint8List?> localPhotoBytes(Ref ref, String location) {
  final store = ref.watch(localPhotoStoreProvider);
  return store.loadPhoto(location);
}
