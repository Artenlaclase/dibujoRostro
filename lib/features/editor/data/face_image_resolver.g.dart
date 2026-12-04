// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_image_resolver.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(faceImageResolver)
final faceImageResolverProvider = FaceImageResolverProvider._();

final class FaceImageResolverProvider
    extends
        $FunctionalProvider<
          FaceImageResolver,
          FaceImageResolver,
          FaceImageResolver
        >
    with $Provider<FaceImageResolver> {
  FaceImageResolverProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'faceImageResolverProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$faceImageResolverHash();

  @$internal
  @override
  $ProviderElement<FaceImageResolver> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FaceImageResolver create(Ref ref) {
    return faceImageResolver(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FaceImageResolver value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FaceImageResolver>(value),
    );
  }
}

String _$faceImageResolverHash() => r'058341c654a6c08388d7d203d937c09a12dfa740';
