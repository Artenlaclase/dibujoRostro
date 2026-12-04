// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_landmark_detector.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(faceLandmarkDetector)
final faceLandmarkDetectorProvider = FaceLandmarkDetectorProvider._();

final class FaceLandmarkDetectorProvider
    extends
        $FunctionalProvider<
          FaceLandmarkDetector,
          FaceLandmarkDetector,
          FaceLandmarkDetector
        >
    with $Provider<FaceLandmarkDetector> {
  FaceLandmarkDetectorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'faceLandmarkDetectorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$faceLandmarkDetectorHash();

  @$internal
  @override
  $ProviderElement<FaceLandmarkDetector> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FaceLandmarkDetector create(Ref ref) {
    return faceLandmarkDetector(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FaceLandmarkDetector value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FaceLandmarkDetector>(value),
    );
  }
}

String _$faceLandmarkDetectorHash() =>
    r'a343ce2276109ed8b1e9a57ce06ac37877dba0a7';
