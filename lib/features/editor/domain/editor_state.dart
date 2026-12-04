import 'package:freezed_annotation/freezed_annotation.dart';

import 'drawing_stroke.dart';
import 'loomis_guide.dart';

part 'editor_state.freezed.dart';

/// Active interaction mode on the editor canvas.
enum EditorToolMode {
  moveGuide('Mover guía'),
  draw('Dibujar');

  const EditorToolMode(this.label);

  final String label;
}

/// Complete immutable state for an editor session.
@freezed
abstract class EditorState with _$EditorState {
  const factory EditorState({
    @Default(LoomisGuide()) LoomisGuide guide,
    @Default(1.0) double guideOpacity,
    @Default(1.5) double guideStrokeWidth,
    @Default(EditorToolMode.moveGuide) EditorToolMode mode,
    @Default(false) bool ghostMode,
    @Default(<DrawingStroke>[]) List<DrawingStroke> strokes,
    DrawingStroke? activeStroke,
    @Default(0xFFF5EFEA) int strokeColorValue,
    @Default(3.5) double strokeWidth,
  }) = _EditorState;

  const EditorState._();

  bool get canUndo => strokes.isNotEmpty;
}
