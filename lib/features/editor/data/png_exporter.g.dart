// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'png_exporter.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pngExporter)
final pngExporterProvider = PngExporterProvider._();

final class PngExporterProvider
    extends $FunctionalProvider<PngExporter, PngExporter, PngExporter>
    with $Provider<PngExporter> {
  PngExporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pngExporterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pngExporterHash();

  @$internal
  @override
  $ProviderElement<PngExporter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PngExporter create(Ref ref) {
    return pngExporter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PngExporter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PngExporter>(value),
    );
  }
}

String _$pngExporterHash() => r'53bcf6e76d3c21b5a0c8e881cec84ea70d4f51cc';
