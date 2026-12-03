import 'package:hive_ce/hive.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'storage_providers.g.dart';

/// Names of the Hive boxes used by the app.
abstract final class HiveBoxes {
  /// JSON-encoded metadata (e.g. uploaded [FaceReference]s), keyed by id.
  static const metadata = 'metadata';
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
