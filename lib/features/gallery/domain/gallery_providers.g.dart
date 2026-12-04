// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gallery_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Repository provider; overridden in `main()` (and in tests).

@ProviderFor(practiceRepository)
final practiceRepositoryProvider = PracticeRepositoryProvider._();

/// Repository provider; overridden in `main()` (and in tests).

final class PracticeRepositoryProvider
    extends
        $FunctionalProvider<
          PracticeRepository,
          PracticeRepository,
          PracticeRepository
        >
    with $Provider<PracticeRepository> {
  /// Repository provider; overridden in `main()` (and in tests).
  PracticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'practiceRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$practiceRepositoryHash();

  @$internal
  @override
  $ProviderElement<PracticeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PracticeRepository create(Ref ref) {
    return practiceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PracticeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PracticeRepository>(value),
    );
  }
}

String _$practiceRepositoryHash() =>
    r'6f75ce9b6a93db25b552f3e739e2cf2ae60717e5';

/// Holds the user's saved practice gallery ordered newest-first.

@ProviderFor(PracticeList)
final practiceListProvider = PracticeListProvider._();

/// Holds the user's saved practice gallery ordered newest-first.
final class PracticeListProvider
    extends $NotifierProvider<PracticeList, List<Practice>> {
  /// Holds the user's saved practice gallery ordered newest-first.
  PracticeListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'practiceListProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$practiceListHash();

  @$internal
  @override
  PracticeList create() => PracticeList();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Practice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Practice>>(value),
    );
  }
}

String _$practiceListHash() => r'ade4f6d6345eb2213ae168b0350ad96c166c3aac';

/// Holds the user's saved practice gallery ordered newest-first.

abstract class _$PracticeList extends $Notifier<List<Practice>> {
  List<Practice> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<List<Practice>, List<Practice>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<Practice>, List<Practice>>,
              List<Practice>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Loads PNG bytes for a single [practice] thumbnail or full-screen view.

@ProviderFor(practiceImageBytes)
final practiceImageBytesProvider = PracticeImageBytesFamily._();

/// Loads PNG bytes for a single [practice] thumbnail or full-screen view.

final class PracticeImageBytesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List?>,
          Uint8List?,
          FutureOr<Uint8List?>
        >
    with $FutureModifier<Uint8List?>, $FutureProvider<Uint8List?> {
  /// Loads PNG bytes for a single [practice] thumbnail or full-screen view.
  PracticeImageBytesProvider._({
    required PracticeImageBytesFamily super.from,
    required Practice super.argument,
  }) : super(
         retry: null,
         name: r'practiceImageBytesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$practiceImageBytesHash();

  @override
  String toString() {
    return r'practiceImageBytesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List?> create(Ref ref) {
    final argument = this.argument as Practice;
    return practiceImageBytes(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PracticeImageBytesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$practiceImageBytesHash() =>
    r'f77053a10c3b08de8bd9fda30325447f2c54a918';

/// Loads PNG bytes for a single [practice] thumbnail or full-screen view.

final class PracticeImageBytesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List?>, Practice> {
  PracticeImageBytesFamily._()
    : super(
        retry: null,
        name: r'practiceImageBytesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Loads PNG bytes for a single [practice] thumbnail or full-screen view.

  PracticeImageBytesProvider call(Practice practice) =>
      PracticeImageBytesProvider._(argument: practice, from: this);

  @override
  String toString() => r'practiceImageBytesProvider';
}
