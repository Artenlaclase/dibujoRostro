// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Repository provider; overridden in `main()` (and in tests).

@ProviderFor(faceRepository)
final faceRepositoryProvider = FaceRepositoryProvider._();

/// Repository provider; overridden in `main()` (and in tests).

final class FaceRepositoryProvider
    extends $FunctionalProvider<FaceRepository, FaceRepository, FaceRepository>
    with $Provider<FaceRepository> {
  /// Repository provider; overridden in `main()` (and in tests).
  FaceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'faceRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$faceRepositoryHash();

  @$internal
  @override
  $ProviderElement<FaceRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FaceRepository create(Ref ref) {
    return faceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FaceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FaceRepository>(value),
    );
  }
}

String _$faceRepositoryHash() => r'f1ca85fcad071b377d276a775f14ef19559a33e5';

/// Holds the full list of faces (user uploads + seed) and exposes mutations.

@ProviderFor(CatalogFaces)
final catalogFacesProvider = CatalogFacesProvider._();

/// Holds the full list of faces (user uploads + seed) and exposes mutations.
final class CatalogFacesProvider
    extends $NotifierProvider<CatalogFaces, List<FaceReference>> {
  /// Holds the full list of faces (user uploads + seed) and exposes mutations.
  CatalogFacesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogFacesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogFacesHash();

  @$internal
  @override
  CatalogFaces create() => CatalogFaces();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<FaceReference> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<FaceReference>>(value),
    );
  }
}

String _$catalogFacesHash() => r'11cde1c02f91dd4f6365a677a4c5fac9c2317b4b';

/// Holds the full list of faces (user uploads + seed) and exposes mutations.

abstract class _$CatalogFaces extends $Notifier<List<FaceReference>> {
  List<FaceReference> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<List<FaceReference>, List<FaceReference>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<FaceReference>, List<FaceReference>>,
              List<FaceReference>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Active category and angle filters for the catalog grid.

@ProviderFor(CatalogFilter)
final catalogFilterProvider = CatalogFilterProvider._();

/// Active category and angle filters for the catalog grid.
final class CatalogFilterProvider
    extends $NotifierProvider<CatalogFilter, FaceFilter> {
  /// Active category and angle filters for the catalog grid.
  CatalogFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogFilterHash();

  @$internal
  @override
  CatalogFilter create() => CatalogFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FaceFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FaceFilter>(value),
    );
  }
}

String _$catalogFilterHash() => r'5c577073a3e84398d6f6ab2b6982227c7f013a28';

/// Active category and angle filters for the catalog grid.

abstract class _$CatalogFilter extends $Notifier<FaceFilter> {
  FaceFilter build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<FaceFilter, FaceFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FaceFilter, FaceFilter>,
              FaceFilter,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Faces matching the current [CatalogFilter].

@ProviderFor(filteredCatalogFaces)
final filteredCatalogFacesProvider = FilteredCatalogFacesProvider._();

/// Faces matching the current [CatalogFilter].

final class FilteredCatalogFacesProvider
    extends
        $FunctionalProvider<
          List<FaceReference>,
          List<FaceReference>,
          List<FaceReference>
        >
    with $Provider<List<FaceReference>> {
  /// Faces matching the current [CatalogFilter].
  FilteredCatalogFacesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredCatalogFacesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredCatalogFacesHash();

  @$internal
  @override
  $ProviderElement<List<FaceReference>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<FaceReference> create(Ref ref) {
    return filteredCatalogFaces(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<FaceReference> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<FaceReference>>(value),
    );
  }
}

String _$filteredCatalogFacesHash() =>
    r'38cbc9f670e8cd1ca3f1f85be50c5e923dbf6cb8';

/// Looks up a single face by [faceId] from the catalog.

@ProviderFor(faceById)
final faceByIdProvider = FaceByIdFamily._();

/// Looks up a single face by [faceId] from the catalog.

final class FaceByIdProvider
    extends $FunctionalProvider<FaceReference?, FaceReference?, FaceReference?>
    with $Provider<FaceReference?> {
  /// Looks up a single face by [faceId] from the catalog.
  FaceByIdProvider._({
    required FaceByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'faceByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$faceByIdHash();

  @override
  String toString() {
    return r'faceByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<FaceReference?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FaceReference? create(Ref ref) {
    final argument = this.argument as String;
    return faceById(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FaceReference? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FaceReference?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FaceByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$faceByIdHash() => r'f5a71d6b640d125213ee5b14b380917141450b8c';

/// Looks up a single face by [faceId] from the catalog.

final class FaceByIdFamily extends $Family
    with $FunctionalFamilyOverride<FaceReference?, String> {
  FaceByIdFamily._()
    : super(
        retry: null,
        name: r'faceByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Looks up a single face by [faceId] from the catalog.

  FaceByIdProvider call(String faceId) =>
      FaceByIdProvider._(argument: faceId, from: this);

  @override
  String toString() => r'faceByIdProvider';
}
