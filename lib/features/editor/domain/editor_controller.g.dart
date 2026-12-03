// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'editor_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages the Loomis guide parameters, interaction mode, and stroke history
/// for a given [faceId].

@ProviderFor(EditorController)
final editorControllerProvider = EditorControllerFamily._();

/// Manages the Loomis guide parameters, interaction mode, and stroke history
/// for a given [faceId].
final class EditorControllerProvider
    extends $NotifierProvider<EditorController, EditorState> {
  /// Manages the Loomis guide parameters, interaction mode, and stroke history
  /// for a given [faceId].
  EditorControllerProvider._({
    required EditorControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'editorControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$editorControllerHash();

  @override
  String toString() {
    return r'editorControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  EditorController create() => EditorController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EditorState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EditorState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is EditorControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$editorControllerHash() => r'0c1ee5f120b45f15c6fa2c9bf0ba3d8b0924a4dd';

/// Manages the Loomis guide parameters, interaction mode, and stroke history
/// for a given [faceId].

final class EditorControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          EditorController,
          EditorState,
          EditorState,
          EditorState,
          String
        > {
  EditorControllerFamily._()
    : super(
        retry: null,
        name: r'editorControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Manages the Loomis guide parameters, interaction mode, and stroke history
  /// for a given [faceId].

  EditorControllerProvider call(String faceId) =>
      EditorControllerProvider._(argument: faceId, from: this);

  @override
  String toString() => r'editorControllerProvider';
}

/// Manages the Loomis guide parameters, interaction mode, and stroke history
/// for a given [faceId].

abstract class _$EditorController extends $Notifier<EditorState> {
  late final _$args = ref.$arg as String;
  String get faceId => _$args;

  EditorState build(String faceId);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<EditorState, EditorState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EditorState, EditorState>,
              EditorState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args));
  }
}
