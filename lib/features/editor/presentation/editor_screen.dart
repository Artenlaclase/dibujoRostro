import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/storage_providers.dart';
import '../../../core/widgets/face_image.dart';
import '../../catalog/domain/catalog_providers.dart';
import '../../catalog/domain/face_reference.dart';
import '../../gallery/domain/gallery_providers.dart';
import '../../gallery/domain/practice_repository.dart';
import '../data/face_image_resolver.dart';
import '../data/face_landmark_detector.dart';
import '../data/png_exporter.dart';
import '../data/pointer_stylus_input_source.dart';
import '../domain/detected_face_landmarks.dart';
import '../domain/drawing_stroke.dart';
import '../domain/editor_controller.dart';
import '../domain/editor_state.dart';
import '../domain/loomis_auto_fitter.dart';
import '../domain/loomis_guide.dart';
import '../domain/stylus_input_source.dart';
import 'canvas_transform_math.dart';
import 'drawing_canvas_painter.dart';
import 'drawing_tools_panel.dart';
import 'editor_onboarding_dialog.dart';
import 'loomis_painter.dart';
import 'loomis_sliders_panel.dart';

/// Interactive Loomis editor: reference photo + auto-fitted vector Loomis guide
/// + freehand drawing layer with `ui.Picture` stroke caching and PNG export.
class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({required this.faceId, super.key});

  final String faceId;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final GlobalKey _exportBoundaryKey = GlobalKey();
  final StrokePictureCache _pictureCache = StrokePictureCache();
  final ActiveStrokeNotifier _activeStrokeNotifier = ActiveStrokeNotifier();
  final TransformationController _transformationController =
      TransformationController();
  final Set<int> _downPointers = <int>{};
  static const LoomisAutoFitter _autoFitter = LoomisAutoFitter();

  StreamSubscription<StylusEvent>? _stylusSubscription;
  StylusInputSource? _subscribedSource;
  Size _canvasSize = Size.zero;
  double _previousScale = 1.0;
  Offset _previousFocalPoint = Offset.zero;
  bool _isExporting = false;
  bool _isAutoFitting = false;
  bool _initialAutoFitTriggered = false;
  bool _onboardingChecked = false;
  bool _showControls = true;
  int? _activePointer;

  void _checkFirstTimeOnboarding() {
    if (_onboardingChecked) {
      return;
    }
    _onboardingChecked = true;
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      if (prefs.getBool(kEditorOnboardingSeenPrefKey) ?? false) {
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_showOnboardingDialog(markSeen: true));
        }
      });
    } on Object {
      // Ignore if SharedPreferences is unavailable in isolated unit tests.
    }
  }

  Future<void> _showOnboardingDialog({bool markSeen = false}) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const EditorOnboardingDialog(),
    );
    if (markSeen) {
      try {
        final prefs = ref.read(sharedPreferencesProvider);
        await prefs.setBool(kEditorOnboardingSeenPrefKey, true);
      } on Object {
        // Ignore storage errors on dismiss.
      }
    }
  }

  @override
  void dispose() {
    unawaited(_stylusSubscription?.cancel());
    _transformationController.dispose();
    _activeStrokeNotifier.dispose();
    _pictureCache.dispose();
    super.dispose();
  }

  void _resetViewport() {
    _transformationController.value = Matrix4.identity();
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || _canvasSize.isEmpty) {
      return;
    }
    final dy = event.scrollDelta.dy;
    if (dy == 0) {
      return;
    }
    final scaleFactor = dy < 0 ? 1.15 : 1.0 / 1.15;
    _transformationController.value = CanvasTransformMath.applyZoomAndPan(
      current: _transformationController.value,
      scaleFactor: scaleFactor,
      focalPoint: event.localPosition,
      viewportSize: _canvasSize,
    );
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _previousScale = 1.0;
    _previousFocalPoint = details.localFocalPoint;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    // Only zoom/pan on 2+ finger gestures (or explicit scale change).
    if (details.pointerCount < 2 && details.scale == 1.0) {
      return;
    }
    if (_canvasSize.isEmpty) {
      return;
    }
    final stepScale = _previousScale > 0
        ? details.scale / _previousScale
        : 1.0;
    final panDelta = details.localFocalPoint - _previousFocalPoint;
    _previousScale = details.scale;
    _previousFocalPoint = details.localFocalPoint;

    _transformationController.value = CanvasTransformMath.applyZoomAndPan(
      current: _transformationController.value,
      scaleFactor: stepScale,
      focalPoint: details.localFocalPoint,
      viewportSize: _canvasSize,
      panDelta: panDelta,
    );
  }

  void _ensureSubscribed(StylusInputSource source) {
    if (identical(_subscribedSource, source)) {
      return;
    }
    unawaited(_stylusSubscription?.cancel());
    _subscribedSource = source;
    _stylusSubscription = source.events.listen(_handleStylusEvent);
  }

  bool _isAngleAutoFitSupported(LoomisViewType viewType) =>
      viewType == LoomisViewType.frontal;

  void _scheduleInitialAutoFit(FaceReference face, LoomisViewType viewType) {
    if (_initialAutoFitTriggered) {
      return;
    }
    final detector = ref.read(faceLandmarkDetectorProvider);
    if (!detector.isSupported || !_isAngleAutoFitSupported(viewType)) {
      _initialAutoFitTriggered = true;
      return;
    }
    _initialAutoFitTriggered = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_runAutoFit(face, silent: true));
      }
    });
  }

  Future<void> _runAutoFit(FaceReference face, {required bool silent}) async {
    if (_isAutoFitting) {
      return;
    }
    final currentViewType = ref
        .read(editorControllerProvider(widget.faceId))
        .guide
        .viewType;
    final detector = ref.read(faceLandmarkDetectorProvider);
    if (!detector.isSupported || !_isAngleAutoFitSupported(currentViewType)) {
      if (!silent && mounted) {
        final message = !detector.isSupported
            ? 'Detección automática no disponible en esta plataforma. '
                  'Ajustá la guía manualmente.'
            : 'Detección automática no disponible para este ángulo. '
                  'Ajustá la guía manualmente.';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
      return;
    }

    setState(() => _isAutoFitting = true);
    try {
      final resolver = ref.read(faceImageResolverProvider);
      final resolved = await resolver.resolve(face);
      if (resolved == null) {
        throw const FaceDetectionException(
          code: FaceDetectionErrorCode.processingFailed,
          message: 'No se pudo cargar la imagen para detectar el rostro.',
        );
      }

      final landmarks = await detector.detectFromFile(resolved.file);
      if (!mounted) {
        return;
      }

      final canvasSize = _canvasSize.isEmpty
          ? const Size(300, 400)
          : _canvasSize;
      final fittedGuide = _autoFitter.fit(
        landmarks: landmarks,
        imageSize: resolved.imageSize,
        canvasSize: canvasSize,
      );

      ref
          .read(editorControllerProvider(widget.faceId).notifier)
          .applyAutoFit(fittedGuide);

      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Guía Loomis auto-ajustada al rostro')),
        );
      }
    } on FaceDetectionException catch (e) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } on Object {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo auto-ajustar la guía')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAutoFitting = false);
      }
    }
  }

  void _handleStylusEvent(StylusEvent event) {
    if (!mounted) {
      return;
    }
    final state = ref.read(editorControllerProvider(widget.faceId));
    final controller = ref.read(
      editorControllerProvider(widget.faceId).notifier,
    );

    final matrix = _transformationController.value;
    final scenePosition = CanvasTransformMath.viewportToScene(
      event.position,
      matrix,
    );
    final sceneDelta = CanvasTransformMath.viewportDeltaToScene(
      event.delta,
      matrix,
    );
    final scenePoint = StrokePoint(
      x: scenePosition.dx,
      y: scenePosition.dy,
      pressure: event.pressure,
      tilt: event.tilt,
      orientation: event.orientation,
    );

    switch (event.phase) {
      case StylusEventPhase.down:
        if (_activePointer != null) {
          return;
        }
        _activePointer = event.pointerId;
        if (state.mode == EditorToolMode.draw) {
          _activeStrokeNotifier.start(
            point: scenePoint,
            colorValue: state.strokeColorValue,
            baseWidth: state.strokeWidth,
          );
          if (kDebugMode) {
            debugPrint('[Stylus] down: $event');
          }
        }
      case StylusEventPhase.move:
        if (_activePointer != event.pointerId) {
          return;
        }
        if (state.mode == EditorToolMode.moveGuide) {
          if (_canvasSize.width > 0 && _canvasSize.height > 0) {
            controller.moveGuideBy(
              sceneDelta.dx / _canvasSize.width,
              sceneDelta.dy / _canvasSize.height,
            );
          }
        } else {
          _activeStrokeNotifier.append(scenePoint);
        }
      case StylusEventPhase.up:
      case StylusEventPhase.cancel:
        if (_activePointer != event.pointerId) {
          return;
        }
        _activePointer = null;
        if (state.mode == EditorToolMode.draw) {
          final committed = _activeStrokeNotifier.takeCommitted();
          if (committed != null) {
            controller.addCommittedStroke(committed);
          }
        }
    }
  }

  Future<void> _exportPng(FaceReference? face) async {
    if (_isExporting) {
      return;
    }
    setState(() => _isExporting = true);
    try {
      final renderObject = _exportBoundaryKey.currentContext
          ?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('No se pudo capturar el lienzo');
      }
      final image = await renderObject.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) {
        throw StateError('No se pudo codificar el PNG');
      }
      final bytes = byteData.buffer.asUint8List();
      final slug = (face?.id ?? widget.faceId).replaceAll(
        RegExp(r'[^a-zA-Z0-9_-]'),
        '_',
      );
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = 'atelier_loomis_${slug}_$timestamp.png';

      final exporter = ref.read(pngExporterProvider);
      final destination = await exporter.exportPng(
        bytes: bytes,
        filename: filename,
      );

      var galleryNote = '';
      try {
        await ref
            .read(practiceListProvider.notifier)
            .savePractice(
              pngBytes: bytes,
              faceLabel: face?.label ?? widget.faceId,
            );
        galleryNote = ' · Guardado en Galería';
      } on PracticeStorageLimitException catch (e) {
        galleryNote = ' (${e.message})';
      } on Object {
        // Gallery persistence is non-fatal when unconfigured (e.g. isolated tests).
      }

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PNG exportado: $destination$galleryNote')),
      );
    } on Object {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al exportar PNG')),
      );
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final face = ref.watch(faceByIdProvider(widget.faceId));
    final editorState = ref.watch(editorControllerProvider(widget.faceId));
    final controller = ref.read(
      editorControllerProvider(widget.faceId).notifier,
    );
    final stylusSource = ref.watch(stylusInputSourceProvider(widget.faceId));
    final detector = ref.watch(faceLandmarkDetectorProvider);
    _ensureSubscribed(stylusSource);

    if (face != null) {
      _scheduleInitialAutoFit(face, editorState.guide.viewType);
      _checkFirstTimeOnboarding();
    }

    final cachedPicture = _pictureCache.sync(editorState.strokes);

    return Scaffold(
      appBar: AppBar(
        title: Text(face?.label ?? 'Editor Loomis'),
        actions: [
          IconButton(
            key: const Key('editor-undo'),
            tooltip: 'Deshacer',
            onPressed: editorState.canUndo ? controller.undoStroke : null,
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            key: const Key('editor-clear'),
            tooltip: 'Borrar todo',
            onPressed: editorState.canUndo ? controller.clearStrokes : null,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
          IconButton(
            key: const Key('editor-reset-zoom'),
            tooltip: 'Centrar imagen',
            onPressed: _resetViewport,
            icon: const Icon(Icons.center_focus_strong_outlined),
          ),
          IconButton(
            key: const Key('editor-ghost'),
            tooltip: editorState.ghostMode
                ? 'Desactivar modo fantasma'
                : 'Modo fantasma',
            isSelected: editorState.ghostMode,
            onPressed: controller.toggleGhostMode,
            icon: Icon(
              editorState.ghostMode
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
          IconButton(
            key: const Key('editor-export'),
            tooltip: 'Exportar PNG',
            onPressed: _isExporting ? null : () => _exportPng(face),
            icon: _isExporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_outlined),
          ),
          IconButton(
            key: const Key('editor-help'),
            tooltip: 'Ayuda',
            onPressed: _showOnboardingDialog,
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: face == null
          ? Center(
              child: Text(
                'Rostro no encontrado: ${widget.faceId}',
                key: const Key('editor-face-id'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 840;
                final canvasWidget = _buildCanvas(
                  face: face,
                  state: editorState,
                  stylusSource: stylusSource,
                  cachedPicture: cachedPicture,
                );
                final controlsPanel = _buildControls(
                  face: face,
                  state: editorState,
                  controller: controller,
                  isAutoFitSupported: detector.isSupported,
                  isWide: isWide,
                );

                if (isWide) {
                  return Row(
                    children: [
                      Expanded(child: canvasWidget),
                      SizedBox(
                        width: 340,
                        child: Material(
                          color: Theme.of(context).colorScheme.surfaceContainer,
                          child: SingleChildScrollView(child: controlsPanel),
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  children: [
                    Expanded(child: canvasWidget),
                    Material(
                      color: Theme.of(context).colorScheme.surfaceContainer,
                      child: SafeArea(
                        top: false,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: constraints.maxHeight * 0.44,
                          ),
                          child: SingleChildScrollView(child: controlsPanel),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildCanvas({
    required FaceReference face,
    required EditorState state,
    required StylusInputSource stylusSource,
    required ui.Picture? cachedPicture,
  }) {
    final pointerSource = stylusSource is PointerStylusInputSource
        ? stylusSource
        : null;

    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: LayoutBuilder(
            builder: (context, canvasConstraints) {
              _canvasSize = canvasConstraints.biggest;
              return Listener(
                key: const Key('editor-canvas-listener'),
                behavior: HitTestBehavior.opaque,
                onPointerSignal: _handlePointerSignal,
                onPointerDown: (event) {
                  _downPointers.add(event.pointer);
                  if (_downPointers.length >= 2) {
                    _activeStrokeNotifier.clear();
                    _activePointer = null;
                    return;
                  }
                  pointerSource?.handlePointerDown(event);
                },
                onPointerMove: (event) {
                  if (_downPointers.length == 1) {
                    pointerSource?.handlePointerMove(event);
                  }
                },
                onPointerUp: (event) {
                  _downPointers.remove(event.pointer);
                  pointerSource?.handlePointerUp(event);
                },
                onPointerCancel: (event) {
                  _downPointers.remove(event.pointer);
                  pointerSource?.handlePointerCancel(event);
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onScaleStart: _handleScaleStart,
                  onScaleUpdate: _handleScaleUpdate,
                  child: ClipRect(
                    child: ValueListenableBuilder<Matrix4>(
                      valueListenable: _transformationController,
                      builder: (context, matrix, child) => Transform(
                        key: const Key('editor-canvas-transform'),
                        transform: matrix,
                        alignment: Alignment.topLeft,
                        child: child,
                      ),
                      child: RepaintBoundary(
                        key: _exportBoundaryKey,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            RepaintBoundary(
                              child: FaceImage(
                                imageUrl: face.imageUrl,
                                localPath: face.localPath,
                                semanticLabel: face.label,
                              ),
                            ),
                            RepaintBoundary(
                              child: CustomPaint(
                                key: const Key('loomis-guide-paint'),
                                isComplex: true,
                                painter: LoomisPainter(
                                  guide: state.guide,
                                  ghostMode: state.ghostMode,
                                  guideOpacity: state.guideOpacity,
                                  guideStrokeWidth: state.guideStrokeWidth,
                                ),
                              ),
                            ),
                            RepaintBoundary(
                              child: CustomPaint(
                                key: const Key('drawing-strokes-paint'),
                                isComplex: true,
                                painter: CommittedStrokesPainter(
                                  cachedPicture: cachedPicture,
                                  strokeCount: state.strokes.length,
                                ),
                              ),
                            ),
                            CustomPaint(
                              key: const Key('active-stroke-paint'),
                              willChange: true,
                              painter: ActiveStrokePainter(
                                notifier: _activeStrokeNotifier,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildControls({
    required FaceReference face,
    required EditorState state,
    required EditorController controller,
    required bool isAutoFitSupported,
    required bool isWide,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<EditorToolMode>(
                  key: const Key('editor-mode-selector'),
                  segments: const [
                    ButtonSegment<EditorToolMode>(
                      value: EditorToolMode.moveGuide,
                      icon: Icon(Icons.open_with),
                      label: Text('Mover guía'),
                    ),
                    ButtonSegment<EditorToolMode>(
                      value: EditorToolMode.draw,
                      icon: Icon(Icons.brush_outlined),
                      label: Text('Dibujar'),
                    ),
                  ],
                  selected: {state.mode},
                  onSelectionChanged: (selection) =>
                      controller.setMode(selection.first),
                ),
              ),
              if (!isWide) ...[
                const SizedBox(width: 8),
                IconButton(
                  key: const Key('toggle-sliders-button'),
                  tooltip: _showControls
                      ? 'Ocultar controles'
                      : 'Mostrar controles',
                  onPressed: () =>
                      setState(() => _showControls = !_showControls),
                  icon: Icon(
                    _showControls ? Icons.expand_more : Icons.expand_less,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (isWide || _showControls) ...[
          const Divider(height: 1),
          if (state.mode == EditorToolMode.draw)
            DrawingToolsPanel(
              selectedColorValue: state.strokeColorValue,
              selectedStrokeWidth: state.strokeWidth,
              onColorSelected: controller.setStrokeColor,
              onStrokeWidthSelected: controller.setStrokeWidth,
            )
          else
            LoomisSlidersPanel(
              guide: state.guide,
              guideOpacity: state.guideOpacity,
              guideStrokeWidth: state.guideStrokeWidth,
              isAutoFitSupported:
                  isAutoFitSupported &&
                  _isAngleAutoFitSupported(state.guide.viewType),
              autoFitDisabledReason: !isAutoFitSupported
                  ? 'Detección automática no disponible en esta plataforma. '
                        'Ajustá la guía manualmente.'
                  : !_isAngleAutoFitSupported(state.guide.viewType)
                  ? 'Detección automática no disponible para este ángulo. '
                        'Ajustá la guía manualmente.'
                  : null,
              isAutoFitting: _isAutoFitting,
              onAutoFit: () => unawaited(_runAutoFit(face, silent: false)),
              onGuideChanged: (updated) =>
                  controller.updateGuide((_) => updated),
              onOpacityChanged: controller.setGuideOpacity,
              onStrokeWidthChanged: controller.setGuideStrokeWidth,
              onReset: () {
                controller.resetGuide();
                if (isAutoFitSupported &&
                    _isAngleAutoFitSupported(state.guide.viewType)) {
                  unawaited(_runAutoFit(face, silent: true));
                }
              },
            ),
        ],
      ],
    );
  }
}
