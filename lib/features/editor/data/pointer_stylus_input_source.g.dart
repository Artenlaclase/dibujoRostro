// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pointer_stylus_input_source.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the platform [StylusInputSource] for an editor session.
///
/// Currently returns [PointerStylusInputSource] on all platforms (`stylet`
/// deferred per ADR-011).

@ProviderFor(stylusInputSource)
final stylusInputSourceProvider = StylusInputSourceFamily._();

/// Provides the platform [StylusInputSource] for an editor session.
///
/// Currently returns [PointerStylusInputSource] on all platforms (`stylet`
/// deferred per ADR-011).

final class StylusInputSourceProvider
    extends
        $FunctionalProvider<
          StylusInputSource,
          StylusInputSource,
          StylusInputSource
        >
    with $Provider<StylusInputSource> {
  /// Provides the platform [StylusInputSource] for an editor session.
  ///
  /// Currently returns [PointerStylusInputSource] on all platforms (`stylet`
  /// deferred per ADR-011).
  StylusInputSourceProvider._({
    required StylusInputSourceFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'stylusInputSourceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$stylusInputSourceHash();

  @override
  String toString() {
    return r'stylusInputSourceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<StylusInputSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StylusInputSource create(Ref ref) {
    final argument = this.argument as String;
    return stylusInputSource(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StylusInputSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StylusInputSource>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is StylusInputSourceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$stylusInputSourceHash() => r'77254f18cd25061d3275b0dbc666a6afc7108b58';

/// Provides the platform [StylusInputSource] for an editor session.
///
/// Currently returns [PointerStylusInputSource] on all platforms (`stylet`
/// deferred per ADR-011).

final class StylusInputSourceFamily extends $Family
    with $FunctionalFamilyOverride<StylusInputSource, String> {
  StylusInputSourceFamily._()
    : super(
        retry: null,
        name: r'stylusInputSourceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides the platform [StylusInputSource] for an editor session.
  ///
  /// Currently returns [PointerStylusInputSource] on all platforms (`stylet`
  /// deferred per ADR-011).

  StylusInputSourceProvider call(String faceId) =>
      StylusInputSourceProvider._(argument: faceId, from: this);

  @override
  String toString() => r'stylusInputSourceProvider';
}
