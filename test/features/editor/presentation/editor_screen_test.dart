import 'dart:typed_data';

import 'package:atelier_loomis/core/storage/local_photo_store.dart';
import 'package:atelier_loomis/core/storage/storage_providers.dart';
import 'package:atelier_loomis/core/theme/app_theme.dart';
import 'package:atelier_loomis/features/catalog/domain/catalog_providers.dart';
import 'package:atelier_loomis/features/catalog/domain/face_angle.dart';
import 'package:atelier_loomis/features/catalog/domain/face_category.dart';
import 'package:atelier_loomis/features/catalog/domain/face_reference.dart';
import 'package:atelier_loomis/features/catalog/domain/face_repository.dart';
import 'package:atelier_loomis/features/editor/data/face_image_resolver.dart';
import 'package:atelier_loomis/features/editor/data/face_landmark_detector.dart';
import 'package:atelier_loomis/features/editor/data/png_exporter.dart';
import 'package:atelier_loomis/features/editor/domain/detected_face_landmarks.dart';
import 'package:atelier_loomis/features/editor/domain/editor_controller.dart';
import 'package:atelier_loomis/features/editor/domain/loomis_guide.dart';
import 'package:atelier_loomis/features/editor/presentation/editor_screen.dart';
import 'package:atelier_loomis/features/editor/presentation/loomis_painter.dart';
import 'package:cross_file/cross_file.dart';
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

class _FakeSupportedDetector implements FaceLandmarkDetector {
  int detectCalls = 0;

  @override
  bool get isSupported => true;

  @override
  Future<DetectedFaceLandmarks> detectFromFile(XFile imageFile) async {
    detectCalls++;
    return const DetectedFaceLandmarks(
      boundingBox: Rect.fromLTRB(170, 160, 430, 540),
      leftEye: Offset(240, 320),
      rightEye: Offset(360, 320),
      noseBase: Offset(300, 415),
      chin: Offset(300, 515),
      leftEar: Offset(165, 330),
      rightEar: Offset(435, 330),
      rollAngle: 12.0,
    );
  }

  @override
  Future<void> dispose() async {}
}

class _FakeFaceImageResolver implements FaceImageResolver {
  @override
  Future<ResolvedFaceImage?> resolve(FaceReference face) async =>
      ResolvedFaceImage(
        file: XFile('fake_face.jpg'),
        imageSize: const Size(600, 800),
      );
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
    FaceReference face = testFace,
    bool onboardingSeen = true,
    _CapturingPngExporter? exporter,
    FaceLandmarkDetector? detector,
    FaceImageResolver? resolver,
  }) async {
    SharedPreferences.setMockInitialValues({
      if (onboardingSeen) 'editor_onboarding_seen': true,
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        localPhotoStoreProvider.overrideWithValue(_EmptyPhotoStore()),
        faceRepositoryProvider.overrideWithValue(
          _SingleFaceRepository(face),
        ),
        if (exporter != null) pngExporterProvider.overrideWithValue(exporter),
        if (detector != null)
          faceLandmarkDetectorProvider.overrideWithValue(detector),
        if (resolver != null)
          faceImageResolverProvider.overrideWithValue(resolver),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: EditorScreen(faceId: face.id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
    'shows Auto-Fit button, fallback notice on unsupported platform, and '
    'updates opacity, stroke width, drag, and ghost mode',
    (tester) async {
      final container = await pumpEditor(tester);

      // Simplified UI: Auto-Fit button present + unsupported platform notice
      expect(find.byKey(const Key('auto-fit-button')), findsOneWidget);
      expect(find.text('✨ Auto-Ajustar guía'), findsOneWidget);
      expect(
        find.byKey(const Key('auto-fit-unsupported-notice')),
        findsOneWidget,
      );

      // Old manual geometry sliders are removed
      expect(find.byKey(const Key('slider-radius')), findsNothing);
      expect(find.byKey(const Key('slider-tilt')), findsNothing);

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
      await tester.tap(find.byKey(const Key('editor-ghost')));
      await tester.pump();
      expect(
        container.read(editorControllerProvider('test-face')).ghostMode,
        isTrue,
      );

      // Move Opacity slider -> updates controller and LoomisPainter
      final opacitySlider = find.byKey(const Key('slider-guide-opacity'));
      await tester.ensureVisible(opacitySlider);
      await tester.drag(opacitySlider, const Offset(-100, 0));
      await tester.pump();

      final updatedOpacity = container
          .read(editorControllerProvider('test-face'))
          .guideOpacity;
      expect(updatedOpacity, lessThan(1.0));
      final painterAfterOpacity =
          tester
                  .widget<CustomPaint>(
                    find.byKey(const Key('loomis-guide-paint')),
                  )
                  .painter!
              as LoomisPainter;
      expect(painterAfterOpacity.guideOpacity, closeTo(updatedOpacity, 1e-6));

      // Move Stroke Width slider -> updates controller and LoomisPainter
      final widthSlider = find.byKey(const Key('slider-guide-stroke-width'));
      await tester.ensureVisible(widthSlider);
      await tester.drag(widthSlider, const Offset(100, 0));
      await tester.pump();

      final updatedWidth = container
          .read(editorControllerProvider('test-face'))
          .guideStrokeWidth;
      expect(updatedWidth, greaterThan(1.5));
      final painterAfterWidth =
          tester
                  .widget<CustomPaint>(
                    find.byKey(const Key('loomis-guide-paint')),
                  )
                  .painter!
              as LoomisPainter;
      expect(
        painterAfterWidth.guideStrokeWidth,
        closeTo(updatedWidth, 1e-6),
      );
    },
  );

  testWidgets('runs Auto-Fit automatically and on button tap when supported', (
    tester,
  ) async {
    final detector = _FakeSupportedDetector();
    final container = await pumpEditor(
      tester,
      detector: detector,
      resolver: _FakeFaceImageResolver(),
    );

    // Unsupported notice is hidden when supported
    expect(find.byKey(const Key('auto-fit-unsupported-notice')), findsNothing);

    // Initial auto-fit ran automatically on load
    expect(detector.detectCalls, 1);
    final fitted = container.read(editorControllerProvider('test-face')).guide;
    expect(fitted.tiltDeg, closeTo(12.0, 1e-6));

    // Manual button tap re-triggers detection
    await tester.tap(find.byKey(const Key('auto-fit-button')));
    await tester.pumpAndSettle();
    expect(detector.detectCalls, 2);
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

  testWidgets(
    'shows DrawingToolsPanel only in Draw mode and applies selected color and width',
    (tester) async {
      final container = await pumpEditor(tester);

      // Hidden in Move Guide mode
      expect(find.byKey(const Key('drawing-tools-panel')), findsNothing);

      // Switch to Draw mode -> palette and stroke width selector appear
      await tester.tap(find.text('Dibujar'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('drawing-tools-panel')), findsOneWidget);

      // Select Sanguine (#8C3A2B) and Thick (6.0)
      await tester.tap(find.byKey(const Key('palette-color-sanguine')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('stroke-width-thick')));
      await tester.pump();

      // Draw a stroke and verify recorded color & baseWidth
      await tester.drag(
        find.byKey(const Key('editor-canvas-listener')),
        const Offset(45, 35),
      );
      await tester.pump();

      final strokes = container
          .read(editorControllerProvider('test-face'))
          .strokes;
      expect(strokes.length, 1);
      expect(strokes.first.colorValue, 0xFF8C3A2B);
      expect(strokes.first.baseWidth, 6.0);

      // Persisted in SharedPreferences
      final prefs = container.read(sharedPreferencesProvider);
      expect(prefs.getInt('editor_stroke_color'), 0xFF8C3A2B);
      expect(prefs.getDouble('editor_stroke_width'), 6.0);
    },
  );

  testWidgets(
    'loads profile LoomisGuide preset and disables Auto-Fit for profile faces',
    (tester) async {
      const profileFace = FaceReference(
        id: 'profile-face',
        category: FaceCategory.woman,
        angle: FaceAngle.profile,
        label: 'Perfil femenino',
      );
      final detector = _FakeSupportedDetector();
      final container = await pumpEditor(
        tester,
        face: profileFace,
        detector: detector,
        resolver: _FakeFaceImageResolver(),
      );

      final guide = container
          .read(editorControllerProvider('profile-face'))
          .guide;
      expect(guide.viewType, LoomisViewType.profile);
      expect(find.text('Guía Loomis · Perfil'), findsOneWidget);
      // Auto-Fit must stay disabled for profile faces even when ML Kit is supported
      expect(detector.detectCalls, 0);
      expect(
        find.byKey(const Key('auto-fit-unsupported-notice')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'loads 3/4 LoomisGuide preset and disables Auto-Fit for threeQuarter faces',
    (tester) async {
      const threeQuarterFace = FaceReference(
        id: 'three-quarter-face',
        category: FaceCategory.man,
        angle: FaceAngle.threeQuarter,
        label: 'Retrato 3/4',
      );
      final detector = _FakeSupportedDetector();
      final container = await pumpEditor(
        tester,
        face: threeQuarterFace,
        detector: detector,
        resolver: _FakeFaceImageResolver(),
      );

      final guide = container
          .read(editorControllerProvider('three-quarter-face'))
          .guide;
      expect(guide.viewType, LoomisViewType.threeQuarter);
      expect(find.text('Guía Loomis · 3/4'), findsOneWidget);
      expect(detector.detectCalls, 0);
      expect(
        find.text(
          'Detección automática no disponible para este ángulo. '
          'Ajustá la guía manualmente.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'expands Ajuste Fino panel and updates LoomisGuide sliders in real time',
    (tester) async {
      final container = await pumpEditor(tester);

      // Collapsed by default -> geometric sliders hidden
      expect(find.byKey(const Key('slider-radius')), findsNothing);

      // Expand "Ajuste Fino"
      final fineTuneTile = find.byKey(const Key('fine-tune-expansion'));
      await tester.ensureVisible(fineTuneTile);
      await tester.tap(fineTuneTile);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('slider-radius')), findsOneWidget);
      expect(find.byKey(const Key('slider-tilt')), findsOneWidget);
      expect(find.byKey(const Key('slider-eye-line')), findsOneWidget);
      expect(find.byKey(const Key('slider-nose-line')), findsOneWidget);
      expect(find.byKey(const Key('slider-chin-line')), findsOneWidget);

      final initialRadius = container
          .read(editorControllerProvider('test-face'))
          .guide
          .radius;

      final radiusSlider = find.byKey(const Key('slider-radius'));
      await tester.ensureVisible(radiusSlider);
      await tester.drag(radiusSlider, const Offset(80, 0));
      await tester.pump();

      final updatedRadius = container
          .read(editorControllerProvider('test-face'))
          .guide
          .radius;
      expect(updatedRadius, isNot(equals(initialRadius)));
    },
  );

  testWidgets(
    'supports 2-finger pinch zoom in Draw mode without stray strokes and resets via button',
    (tester) async {
      final container = await pumpEditor(tester);

      // Switch to Draw mode
      await tester.tap(find.text('Dibujar'));
      await tester.pumpAndSettle();

      final canvasFinder = find.byKey(const Key('editor-canvas-listener'));
      final rect = tester.getRect(canvasFinder);
      final center = rect.center;

      // Simulate 2-finger pinch-out gesture
      final finger1 = await tester.startGesture(
        center + const Offset(-20, 0),
        pointer: 10,
      );
      final finger2 = await tester.startGesture(
        center + const Offset(20, 0),
        pointer: 11,
      );
      await tester.pump();

      await finger1.moveBy(const Offset(-40, 0));
      await finger2.moveBy(const Offset(40, 0));
      await tester.pump();

      await finger1.up();
      await finger2.up();
      await tester.pumpAndSettle();

      // Transform scale increased > 1.0
      final transformWidget = tester.widget<Transform>(
        find.byKey(const Key('editor-canvas-transform')),
      );
      expect(transformWidget.transform.getMaxScaleOnAxis(), greaterThan(1.2));

      // No stray stroke was committed by the 2-finger pinch
      expect(
        container.read(editorControllerProvider('test-face')).strokes,
        isEmpty,
      );

      // Drawing 1-finger stroke while zoomed still works cleanly
      await tester.drag(canvasFinder, const Offset(40, 30));
      await tester.pump();
      expect(
        container.read(editorControllerProvider('test-face')).strokes.length,
        1,
      );

      // Tap "Centrar imagen" -> resets zoom back to 1.0
      await tester.tap(find.byKey(const Key('editor-reset-zoom')));
      await tester.pumpAndSettle();

      final resetTransform = tester.widget<Transform>(
        find.byKey(const Key('editor-canvas-transform')),
      );
      expect(resetTransform.transform.getMaxScaleOnAxis(), closeTo(1.0, 1e-6));
    },
  );

  testWidgets(
    'shows onboarding dialog on first visit, persists dismissal, and reopens via Help button',
    (tester) async {
      final container = await pumpEditor(tester, onboardingSeen: false);

      // Shown automatically on first entry
      expect(find.byKey(const Key('editor-onboarding-dialog')), findsOneWidget);
      expect(
        find.text('Mové la guía o usá Auto-Ajustar para alinearla al rostro.'),
        findsOneWidget,
      );

      // Dismiss and verify persisted flag
      await tester.tap(find.byKey(const Key('onboarding-dismiss-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('editor-onboarding-dialog')), findsNothing);
      final prefs = container.read(sharedPreferencesProvider);
      expect(prefs.getBool('editor_onboarding_seen'), isTrue);

      // Reopen via '?' Help button in AppBar
      await tester.tap(find.byKey(const Key('editor-help')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('editor-onboarding-dialog')), findsOneWidget);
    },
  );
}
