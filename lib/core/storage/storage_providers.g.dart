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
