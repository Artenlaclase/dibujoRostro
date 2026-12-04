import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/face_image.dart';
import '../../catalog/domain/catalog_providers.dart';
import '../../catalog/domain/face_reference.dart';
import '../data/png_exporter.dart';
import '../data/pointer_stylus_input_source.dart';
import '../domain/editor_controller.dart';
import '../domain/editor_state.dart';
import '../domain/stylus_input_source.dart';
import 'drawing_canvas_painter.dart';
import 'loomis_painter.dart';
import 'loomis_sliders_panel.dart';

/// Interactive Loomis editor: reference photo + adjustable vector Loomis guide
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
  StreamSubscription<StylusEvent>? _stylusSubscription;
  StylusInputSource? _subscribedSource;
  Size _canvasSize = Size.zero;
  bool _isExporting = false;
  bool _showSliders = true;
  int? _activePointer;

  @override
  void dispose() {
    unawaited(_stylusSubscription?.cancel());
    _pictureCache.dispose();
    super.dispose();
  }

  void _ensureSubscribed(StylusInputSource source) {
    if (identical(_subscribedSource, source)) {
      return;
    }
    unawaited(_stylusSubscription?.cancel());
    _subscribedSource = source;
    _stylusSubscription = source.events.listen(_handleStylusEvent);
  }

  void _handleStylusEvent(StylusEvent event) {
    if (!mounted) {
      return;
    }
    final state = ref.read(editorControllerProvider(widget.faceId));
    final controller = ref.read(
      editorControllerProvider(widget.faceId).notifier,
    );

    switch (event.phase) {
      case StylusEventPhase.down:
        if (_activePointer != null) {
          return;
        }
        _activePointer = event.pointerId;
        if (state.mode == EditorToolMode.draw) {
          controller.recordStrokePoint(event);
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
              event.delta.dx / _canvasSize.width,
              event.delta.dy / _canvasSize.height,
            );
          }
        } else {
          controller.recordStrokePoint(event);
        }
      case StylusEventPhase.up:
      case StylusEventPhase.cancel:
        if (_activePointer != event.pointerId) {
          return;
        }
        _activePointer = null;
        if (state.mode == EditorToolMode.draw) {
          controller.recordStrokePoint(event);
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
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PNG exportado: $destination')),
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
    _ensureSubscribed(stylusSource);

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
                  state: editorState,
                  controller: controller,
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
                onPointerDown: pointerSource?.handlePointerDown,
                onPointerMove: pointerSource?.handlePointerMove,
                onPointerUp: pointerSource?.handlePointerUp,
                onPointerCancel: pointerSource?.handlePointerCancel,
                child: ClipRect(
                  child: RepaintBoundary(
                    key: _exportBoundaryKey,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        FaceImage(
                          imageUrl: face.imageUrl,
                          localPath: face.localPath,
                          semanticLabel: face.label,
                        ),
                        RepaintBoundary(
                          child: CustomPaint(
                            key: const Key('loomis-guide-paint'),
                            isComplex: true,
                            painter: LoomisPainter(
                              guide: state.guide,
                              ghostMode: state.ghostMode,
                            ),
                          ),
                        ),
                        CustomPaint(
                          key: const Key('drawing-strokes-paint'),
                          painter: DrawingCanvasPainter(
                            cachedPicture: cachedPicture,
                            activeStroke: state.activeStroke,
                            strokeCount: state.strokes.length,
                          ),
                        ),
                      ],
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
    required EditorState state,
    required EditorController controller,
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
                  tooltip: _showSliders
                      ? 'Ocultar controles'
                      : 'Mostrar controles',
                  onPressed: () => setState(() => _showSliders = !_showSliders),
                  icon: Icon(
                    _showSliders ? Icons.expand_more : Icons.expand_less,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (isWide || _showSliders) ...[
          const Divider(height: 1),
          LoomisSlidersPanel(
            guide: state.guide,
            onChanged: (updated) => controller.updateGuide((_) => updated),
            onReset: controller.resetGuide,
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
