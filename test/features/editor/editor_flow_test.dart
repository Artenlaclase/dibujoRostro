import 'dart:typed_data';

import 'package:atelier_loomis/app.dart';
import 'package:atelier_loomis/core/storage/local_photo_store.dart';
import 'package:atelier_loomis/core/storage/storage_providers.dart';
import 'package:atelier_loomis/features/catalog/domain/catalog_providers.dart';
import 'package:atelier_loomis/features/catalog/domain/face_angle.dart';
import 'package:atelier_loomis/features/catalog/domain/face_category.dart';
import 'package:atelier_loomis/features/catalog/domain/face_reference.dart';
import 'package:atelier_loomis/features/catalog/domain/face_repository.dart';
import 'package:atelier_loomis/features/editor/data/png_exporter.dart';
import 'package:atelier_loomis/features/editor/domain/editor_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FlowFaceRepository implements FaceRepository {
  _FlowFaceRepository(List<FaceReference> initial)
    : _faces = List<FaceReference>.from(initial);

  final List<FaceReference> _faces;

  @override
  List<FaceReference> getAll() => List<FaceReference>.unmodifiable(_faces);

  @override
  FaceReference? getById(String id) {
    for (final face in _faces) {
      if (face.id == id) {
        return face;
      }
    }
    return null;
  }

  @override
  Future<void> addUserFace(FaceReference face) async {
    _faces.insert(0, face);
  }

  @override
  Future<void> deleteUserFace(String id) async {
    _faces.removeWhere((f) => f.id == id);
  }
}

class _FlowPhotoStore implements LocalPhotoStore {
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

class _FlowPngExporter implements PngExporter {
  Uint8List? exportedBytes;
  String? exportedFilename;

  @override
  Future<String> exportPng({
    required Uint8List bytes,
    required String filename,
  }) async {
    exportedBytes = bytes;
    exportedFilename = filename;
    return '/exports/$filename';
  }
}

void main() {
  testWidgets(
    'full flow: catalog -> filters -> editor -> draw -> undo -> draw -> export PNG',
    (tester) async {
      SharedPreferences.setMockInitialValues({'editor_onboarding_seen': true});
      final prefs = await SharedPreferences.getInstance();
      final exporter = _FlowPngExporter();
      final repo = _FlowFaceRepository(const [
        FaceReference(
          id: 'flow-woman-frontal',
          category: FaceCategory.woman,
          angle: FaceAngle.frontal,
          label: 'Estudio femenino frontal',
        ),
        FaceReference(
          id: 'flow-man-profile',
          category: FaceCategory.man,
          angle: FaceAngle.profile,
          label: 'Perfil masculino',
        ),
        FaceReference(
          id: 'flow-child-34',
          category: FaceCategory.child,
          angle: FaceAngle.threeQuarter,
          label: 'Infantil 3/4',
        ),
      ]);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          localPhotoStoreProvider.overrideWithValue(_FlowPhotoStore()),
          faceRepositoryProvider.overrideWithValue(repo),
          pngExporterProvider.overrideWithValue(exporter),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const AtelierApp(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Catalog loads all 3 faces
      expect(
        find.byKey(const Key('face-card-flow-woman-frontal')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('face-card-flow-man-profile')),
        findsOneWidget,
      );

      // 2. Apply category & angle filters
      await tester.tap(find.byKey(const Key('filter-category-woman')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('filter-angle-frontal')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('face-card-flow-woman-frontal')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('face-card-flow-man-profile')), findsNothing);
      expect(find.byKey(const Key('face-card-flow-child-34')), findsNothing);

      // 3. Tap filtered face -> navigates to EditorScreen
      await tester.tap(find.byKey(const Key('face-card-flow-woman-frontal')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('loomis-guide-paint')), findsOneWidget);
      expect(find.text('Estudio femenino frontal'), findsOneWidget);

      // 4. Switch to Draw mode -> palette and stroke width selector appear
      await tester.tap(find.text('Dibujar'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('drawing-tools-panel')), findsOneWidget);

      // 5. Choose Cobalt Blue (#2E6DA4) and Thick (6.0)
      await tester.tap(find.byKey(const Key('palette-color-cobalt')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('stroke-width-thick')));
      await tester.pump();

      // 6. Draw first stroke
      final canvas = find.byKey(const Key('editor-canvas-listener'));
      await tester.drag(canvas, const Offset(60, 40));
      await tester.pump();

      final afterFirst = container
          .read(editorControllerProvider('flow-woman-frontal'))
          .strokes;
      expect(afterFirst.length, 1);
      expect(afterFirst.first.colorValue, 0xFF2E6DA4);
      expect(afterFirst.first.baseWidth, 6.0);

      // 7. Undo the first stroke
      await tester.tap(find.byKey(const Key('editor-undo')));
      await tester.pump();
      expect(
        container.read(editorControllerProvider('flow-woman-frontal')).strokes,
        isEmpty,
      );

      // 8. Draw a second stroke
      await tester.drag(canvas, const Offset(-45, 55));
      await tester.pump();
      expect(
        container
            .read(editorControllerProvider('flow-woman-frontal'))
            .strokes
            .length,
        1,
      );

      // 9. Export PNG and verify valid PNG output
      await tester.tap(find.byKey(const Key('editor-export')));
      await tester.pump();
      await tester.runAsync(() async {
        for (var i = 0; i < 40 && exporter.exportedBytes == null; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      await tester.pumpAndSettle();

      expect(exporter.exportedBytes, isNotNull);
      expect(exporter.exportedBytes!.length, greaterThan(8));
      expect(
        exporter.exportedBytes!.sublist(0, 4),
        equals([0x89, 0x50, 0x4E, 0x47]),
      );
      expect(exporter.exportedFilename, endsWith('.png'));

      // 10. Navigate back to catalog
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('face-card-flow-woman-frontal')),
        findsOneWidget,
      );
    },
  );
}
