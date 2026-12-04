import 'package:freezed_annotation/freezed_annotation.dart';

part 'loomis_guide.freezed.dart';
part 'loomis_guide.g.dart';

/// Viewing angle preset for the Loomis head construction overlay.
enum LoomisViewType {
  frontal('Frontal'),
  threeQuarter('3/4'),
  profile('Perfil');

  const LoomisViewType(this.label);

  final String label;
}

/// Immutable parameters describing the Loomis head construction overlay.
///
/// [centerX] and [centerY] are normalized to `[0.0, 1.0]` relative to canvas
/// width/height. [radius] is normalized relative to `min(width, height)`.
/// Line and offset factors are multiples of the cranial sphere radius.
@freezed
abstract class LoomisGuide with _$LoomisGuide {
  const factory LoomisGuide({
    @Default(LoomisViewType.frontal) LoomisViewType viewType,
    @Default(0.5) double centerX,
    @Default(0.42) double centerY,
    @Default(0.24) double radius,
    @Default(0.0) double tiltDeg,
    @Default(0.22) double eyeLineFactor,
    @Default(0.66) double noseLineFactor,
    @Default(1.32) double chinLineFactor,
    @Default(0.78) double jawWidthFactor,
    @Default(1.0) double facingDirection,
    @Default(0.38) double threeQuarterShiftFactor,
    @Default(1.22) double noseOffsetX,
    @Default(0.88) double jawOffsetX,
    @Default(-0.18) double earCenterX,
  }) = _LoomisGuide;

  /// Creates a preset [LoomisGuide] tuned for [viewType].
  factory LoomisGuide.forViewType(LoomisViewType viewType) => switch (viewType) {
    LoomisViewType.frontal => const LoomisGuide(),
    LoomisViewType.threeQuarter => const LoomisGuide(
      viewType: LoomisViewType.threeQuarter,
      centerX: 0.48,
    ),
    LoomisViewType.profile => const LoomisGuide(
      viewType: LoomisViewType.profile,
      centerX: 0.44,
    ),
  };

  factory LoomisGuide.fromJson(Map<String, dynamic> json) =>
      _$LoomisGuideFromJson(json);
}
