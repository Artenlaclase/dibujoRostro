import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/storage_providers.dart';
import '../../catalog/domain/catalog_providers.dart';
import '../../catalog/domain/face_angle.dart';
import 'drawing_stroke.dart';
import 'editor_state.dart';
import 'loomis_guide.dart';
import 'stylus_input_source.dart';

part 'editor_controller.g.dart';

const String _kStrokeColorPrefKey = 'editor_stroke_color';
const String _kStrokeWidthPrefKey = 'editor_stroke_width';

/// Manages the Loomis guide parameters, interaction mode, and stroke history
/// for a given [faceId].
@riverpod
class EditorController extends _$EditorController {
  @override
  EditorState build(String faceId) {
    final prefs = _tryReadPrefs();
    final savedColor = prefs?.getInt(_kStrokeColorPrefKey);
    final savedWidth = prefs?.getDouble(_kStrokeWidthPrefKey);
    final viewType = _resolveInitialViewType(faceId);
    return EditorState(
      guide: LoomisGuide.forViewType(viewType),
      strokeColorValue: savedColor ?? 0xFFFFFFFF,
      strokeWidth: (savedWidth ?? 3.0).clamp(1.0, 24.0),
    );
  }

  LoomisViewType _resolveInitialViewType(String faceId) {
    try {
      final face = ref.read(faceByIdProvider(faceId));
      return switch (face?.angle) {
        FaceAngle.threeQuarter => LoomisViewType.threeQuarter,
        FaceAngle.profile => LoomisViewType.profile,
        FaceAngle.frontal || null => LoomisViewType.frontal,
      };
    } on Object {
      return LoomisViewType.frontal;
    }
  }

  SharedPreferences? _tryReadPrefs() {
    try {
      return ref.read(sharedPreferencesProvider);
    } on Object {
      return null;
    }
  }

  void setMode(EditorToolMode mode) {
    state = state.copyWith(mode: mode);
  }

  void toggleGhostMode() {
    state = state.copyWith(ghostMode: !state.ghostMode);
  }

  void setGuideOpacity(double opacity) {
    state = state.copyWith(guideOpacity: opacity.clamp(0.0, 1.0));
  }

  void setGuideStrokeWidth(double strokeWidth) {
    state = state.copyWith(guideStrokeWidth: strokeWidth.clamp(1.0, 5.0));
  }

  void applyAutoFit(LoomisGuide newGuide) {
    state = state.copyWith(
      guide: newGuide.copyWith(viewType: state.guide.viewType),
    );
  }

  void updateGuide(LoomisGuide Function(LoomisGuide current) updater) {
    state = state.copyWith(guide: updater(state.guide));
  }

  void moveGuideBy(double dxNormalized, double dyNormalized) {
    final g = state.guide;
    state = state.copyWith(
      guide: g.copyWith(
        centerX: (g.centerX + dxNormalized).clamp(0.05, 0.95),
        centerY: (g.centerY + dyNormalized).clamp(0.05, 0.95),
      ),
    );
  }

  void resetGuide() {
    state = state.copyWith(
      guide: LoomisGuide.forViewType(state.guide.viewType),
      guideOpacity: 1.0,
      guideStrokeWidth: 1.5,
    );
  }

  /// Handles a normalized [StylusEvent] for drawing mode, preserving pressure,
  /// tilt, and orientation on each recorded [StrokePoint].
  void recordStrokePoint(StylusEvent event) {
    switch (event.phase) {
      case StylusEventPhase.down:
        startStroke(StrokePoint.fromStylusEvent(event));
      case StylusEventPhase.move:
        appendStrokePoint(StrokePoint.fromStylusEvent(event));
      case StylusEventPhase.up:
      case StylusEventPhase.cancel:
        commitStroke();
    }
  }

  /// Commits a finalized [stroke] directly into the stroke history (used when
  /// the active stroke is buffered outside Riverpod via `ActiveStrokeNotifier`).
  void addCommittedStroke(DrawingStroke stroke) {
    if (stroke.points.isEmpty) {
      return;
    }
    state = state.copyWith(
      strokes: List<DrawingStroke>.unmodifiable([...state.strokes, stroke]),
      activeStroke: null,
    );
  }

  void startStroke(StrokePoint point) {
    state = state.copyWith(
      activeStroke: DrawingStroke(
        points: List<StrokePoint>.unmodifiable([point]),
        colorValue: state.strokeColorValue,
        baseWidth: state.strokeWidth,
      ),
    );
  }

  void appendStrokePoint(StrokePoint point) {
    final active = state.activeStroke;
    if (active == null) {
      return;
    }
    state = state.copyWith(activeStroke: active.append(point));
  }

  void commitStroke() {
    final active = state.activeStroke;
    if (active == null || active.points.isEmpty) {
      state = state.copyWith(activeStroke: null);
      return;
    }
    state = state.copyWith(
      strokes: List<DrawingStroke>.unmodifiable([...state.strokes, active]),
      activeStroke: null,
    );
  }

  void undoStroke() {
    if (state.strokes.isEmpty) {
      return;
    }
    state = state.copyWith(
      strokes: List<DrawingStroke>.unmodifiable(
        state.strokes.sublist(0, state.strokes.length - 1),
      ),
    );
  }

  void clearStrokes() {
    state = state.copyWith(
      strokes: const <DrawingStroke>[],
      activeStroke: null,
    );
  }

  void setStrokeColor(int colorValue) {
    state = state.copyWith(strokeColorValue: colorValue);
    final prefs = _tryReadPrefs();
    if (prefs != null) {
      unawaited(prefs.setInt(_kStrokeColorPrefKey, colorValue));
    }
  }

  void setStrokeWidth(double width) {
    final clamped = width.clamp(1.0, 24.0);
    state = state.copyWith(strokeWidth: clamped);
    final prefs = _tryReadPrefs();
    if (prefs != null) {
      unawaited(prefs.setDouble(_kStrokeWidthPrefKey, clamped));
    }
  }
}
