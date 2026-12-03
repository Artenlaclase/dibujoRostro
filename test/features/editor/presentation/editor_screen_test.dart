import 'dart:typed_data';

import 'package:atelier_loomis/core/storage/local_photo_store.dart';
import 'package:atelier_loomis/core/storage/storage_providers.dart';
import 'package:atelier_loomis/core/theme/app_theme.dart';
import 'package:atelier_loomis/features/catalog/domain/catalog_providers.dart';
import 'package:atelier_loomis/features/catalog/domain/face_angle.dart';
import 'package:atelier_loomis/features/catalog/domain/face_category.dart';
import 'package:atelier_loomis/features/catalog/domain/face_reference.dart';
import 'package:atelier_loomis/features/catalog/domain/face_repository.dart';
import 'package:atelier_loomis/features/editor/data/png_exporter.dart';
import 'package:atelier_loomis/features/editor/domain/editor_controller.dart';
import 'package:atelier_loomis/features/editor/presentation/editor_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SingleFaceRepository implements FaceRepository {
  _SingleFaceRepository(this._face);

  final FaceReference _face;

  @override
  List<FaceReference> getAll() => [_face];

  @override
  FaceReference? getById(String id) => id == _face.id ? _face : null;

  @override
  Future<void> addUserFace(FaceReference face) async {}

  @override
  Future<void> deleteUserFace(String id) async {}
}

class _EmptyPhotoStore implements LocalPhotoStore {
  @override
  Future<String> savePhoto({
    required String id,
    required Uint8List bytes,
  }) async => id;

  @override
  Future<Uint8List?> loadPhoto(String location) async => null;

  @override
  Future<void> deletePhoto(String location) async {}
}

class _CapturingPngExporter implements PngExporter {
  Uint8List? lastBytes;
  String? lastFilename;

  @override
  Future<String> exportPng({
    required Uint8List bytes,
    required String filename,
  }) async {
    lastBytes = bytes;
    lastFilename = filename;
    return '/exports/$filename';
  }
}

void main() {
  const testFace = FaceReference(
    id: 'test-face',
    category: FaceCategory.woman,
    angle: FaceAngle.frontal,
    label: 'Estudio Loomis',
  );

  Future<ProviderContainer> pumpEditor(
    WidgetTester tester, {
    _CapturingPngExporter? exporter,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        localPhotoStoreProvider.overrideWithValue(_EmptyPhotoStore()),
        faceRepositoryProvider.overrideWithValue(
          _SingleFaceRepository(testFace),
        ),
        if (exporter != null) pngExporterProvider.overrideWithValue(exporter),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const EditorScreen(faceId: 'test-face'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('updates Loomis guide via sliders, drag, and ghost mode', (
    tester,
  ) async {
    final container = await pumpEditor(tester);

    final initialGuide = container
        .read(editorControllerProvider('test-face'))
        .guide;

    // Drag canvas in Move Guide mode -> center shifts
    await tester.drag(
      find.byKey(const Key('editor-canvas-listener')),
      const Offset(40, 30),
    );
    await tester.pump();

    final movedGuide = container
        .read(editorControllerProvider('test-face'))
        .guide;
    expect(movedGuide.centerX, greaterThan(initialGuide.centerX));
    expect(movedGuide.centerY, greaterThan(initialGuide.centerY));

    // Toggle ghost mode
    expect(
      container.read(editorControllerProvider('test-face')).ghostMode,
      isFalse,
    );
    await tester.tap(find.byKey(const Key('editor-ghost')));
    await tester.pump();
    expect(
      container.read(editorControllerProvider('test-face')).ghostMode,
      isTrue,
    );

    // Move radius slider -> radius changes
    final radiusSlider = find.byKey(const Key('slider-radius'));
    await tester.ensureVisible(radiusSlider);
    await tester.drag(radiusSlider, const Offset(80, 0));
    await tester.pump();
    expect(
      container.read(editorControllerProvider('test-face')).guide.radius,
      isNot(equals(initialGuide.radius)),
    );
  });

  testWidgets('draws strokes, undoes, clears, and exports valid PNG', (
    tester,
  ) async {
    final exporter = _CapturingPngExporter();
    final container = await pumpEditor(tester, exporter: exporter);

    // Switch to Draw mode
    await tester.tap(find.text('Dibujar'));
    await tester.pumpAndSettle();

    // Draw first stroke
    final canvasFinder = find.byKey(const Key('editor-canvas-listener'));
    await tester.drag(canvasFinder, const Offset(50, 40));
    await tester.pump();

    expect(
      container.read(editorControllerProvider('test-face')).strokes.length,
      1,
    );

    // Draw second stroke
    await tester.drag(canvasFinder, const Offset(-30, 60));
    await tester.pump();

    expect(
      container.read(editorControllerProvider('test-face')).strokes.length,
      2,
    );

    // Undo pops the last stroke
    await tester.tap(find.byKey(const Key('editor-undo')));
    await tester.pump();
    expect(
      container.read(editorControllerProvider('test-face')).strokes.length,
      1,
    );

    // Export PNG captures valid PNG bytes (toImage/toByteData uses real engine async)
    await tester.tap(find.byKey(const Key('editor-export')));
    await tester.pump();
    await tester.runAsync(() async {
      for (var i = 0; i < 40 && exporter.lastBytes == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pumpAndSettle();

    expect(exporter.lastBytes, isNotNull);
    expect(exporter.lastBytes!.length, greaterThan(8));
    // PNG magic header: 0x89 'P' 'N' 'G'
    expect(
      exporter.lastBytes!.sublist(0, 4),
      equals([0x89, 0x50, 0x4E, 0x47]),
    );
    expect(exporter.lastFilename, endsWith('.png'));

    // Clear removes all strokes
    await tester.tap(find.byKey(const Key('editor-clear')));
    await tester.pump();
    expect(
      container.read(editorControllerProvider('test-face')).strokes,
      isEmpty,
    );
  });
}
