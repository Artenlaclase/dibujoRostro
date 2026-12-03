import 'package:freezed_annotation/freezed_annotation.dart';

part 'loomis_guide.freezed.dart';
part 'loomis_guide.g.dart';

/// Immutable parameters describing the Loomis head construction overlay.
///
/// [centerX] and [centerY] are normalized to `[0.0, 1.0]` relative to canvas
/// width/height. [radius] is normalized relative to `min(width, height)`.
/// Line factors are multiples of the cranial sphere radius measured downward
/// from the brow line (sphere equator = 0).
@freezed
abstract class LoomisGuide with _$LoomisGuide {
  const factory LoomisGuide({
    @Default(0.5) double centerX,
    @Default(0.42) double centerY,
    @Default(0.24) double radius,
    @Default(0.0) double tiltDeg,
    @Default(0.22) double eyeLineFactor,
    @Default(0.66) double noseLineFactor,
    @Default(1.32) double chinLineFactor,
    @Default(0.78) double jawWidthFactor,
  }) = _LoomisGuide;

  factory LoomisGuide.fromJson(Map<String, dynamic> json) =>
      _$LoomisGuideFromJson(json);
}
