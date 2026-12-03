// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Synchronous [SharedPreferences] instance.
///
/// Must be overridden in `main()` (and in tests) after async initialisation.

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// Synchronous [SharedPreferences] instance.
///
/// Must be overridden in `main()` (and in tests) after async initialisation.

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences,
          SharedPreferences,
          SharedPreferences
        >
    with $Provider<SharedPreferences> {
  /// Synchronous [SharedPreferences] instance.
  ///
  /// Must be overridden in `main()` (and in tests) after async initialisation.
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'81d3d8618b07e864cee9c277a7398b6a0f0e48eb';

/// Opened Hive box holding JSON metadata.
///
/// Must be overridden in `main()` (and in tests) after `Hive.openBox`.

@ProviderFor(metadataBox)
final metadataBoxProvider = MetadataBoxProvider._();

/// Opened Hive box holding JSON metadata.
///
/// Must be overridden in `main()` (and in tests) after `Hive.openBox`.

final class MetadataBoxProvider
    extends $FunctionalProvider<Box<String>, Box<String>, Box<String>>
    with $Provider<Box<String>> {
  /// Opened Hive box holding JSON metadata.
  ///
  /// Must be overridden in `main()` (and in tests) after `Hive.openBox`.
  MetadataBoxProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'metadataBoxProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$metadataBoxHash();

  @$internal
  @override
  $ProviderElement<Box<String>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Box<String> create(Ref ref) {
    return metadataBox(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Box<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Box<String>>(value),
    );
  }
}

String _$metadataBoxHash() => r'e90d9604782409eb6e9fda4a66b40780f5795d52';

/// Platform-specific store for user-uploaded photo bytes.
///
/// Must be overridden in `main()` (and in tests).

@ProviderFor(localPhotoStore)
final localPhotoStoreProvider = LocalPhotoStoreProvider._();

/// Platform-specific store for user-uploaded photo bytes.
///
/// Must be overridden in `main()` (and in tests).

final class LocalPhotoStoreProvider
    extends
        $FunctionalProvider<LocalPhotoStore, LocalPhotoStore, LocalPhotoStore>
    with $Provider<LocalPhotoStore> {
  /// Platform-specific store for user-uploaded photo bytes.
  ///
  /// Must be overridden in `main()` (and in tests).
  LocalPhotoStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localPhotoStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localPhotoStoreHash();

  @$internal
  @override
  $ProviderElement<LocalPhotoStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocalPhotoStore create(Ref ref) {
    return localPhotoStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocalPhotoStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocalPhotoStore>(value),
    );
  }
}

String _$localPhotoStoreHash() => r'fbd9fbec561eb626f99e54fec403e4c3a1f71dce';

/// Loads bytes for a locally stored photo at [location].

@ProviderFor(localPhotoBytes)
final localPhotoBytesProvider = LocalPhotoBytesFamily._();

/// Loads bytes for a locally stored photo at [location].

final class LocalPhotoBytesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List?>,
          Uint8List?,
          FutureOr<Uint8List?>
        >
    with $FutureModifier<Uint8List?>, $FutureProvider<Uint8List?> {
  /// Loads bytes for a locally stored photo at [location].
  LocalPhotoBytesProvider._({
    required LocalPhotoBytesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'localPhotoBytesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$localPhotoBytesHash();

  @override
  String toString() {
    return r'localPhotoBytesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List?> create(Ref ref) {
    final argument = this.argument as String;
    return localPhotoBytes(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LocalPhotoBytesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$localPhotoBytesHash() => r'5f731ce1938d4cecf3388726a141fa3b876e401a';

/// Loads bytes for a locally stored photo at [location].

final class LocalPhotoBytesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List?>, String> {
  LocalPhotoBytesFamily._()
    : super(
        retry: null,
        name: r'localPhotoBytesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Loads bytes for a locally stored photo at [location].

  LocalPhotoBytesProvider call(String location) =>
      LocalPhotoBytesProvider._(argument: location, from: this);

  @override
  String toString() => r'localPhotoBytesProvider';
}
