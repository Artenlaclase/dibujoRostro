// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loomis_guide.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LoomisGuide _$LoomisGuideFromJson(Map<String, dynamic> json) => _LoomisGuide(
  viewType:
      $enumDecodeNullable(_$LoomisViewTypeEnumMap, json['view_type']) ??
      LoomisViewType.frontal,
  centerX: (json['center_x'] as num?)?.toDouble() ?? 0.5,
  centerY: (json['center_y'] as num?)?.toDouble() ?? 0.42,
  radius: (json['radius'] as num?)?.toDouble() ?? 0.24,
  tiltDeg: (json['tilt_deg'] as num?)?.toDouble() ?? 0.0,
  eyeLineFactor: (json['eye_line_factor'] as num?)?.toDouble() ?? 0.22,
  noseLineFactor: (json['nose_line_factor'] as num?)?.toDouble() ?? 0.66,
  chinLineFactor: (json['chin_line_factor'] as num?)?.toDouble() ?? 1.32,
  jawWidthFactor: (json['jaw_width_factor'] as num?)?.toDouble() ?? 0.78,
  facingDirection: (json['facing_direction'] as num?)?.toDouble() ?? 1.0,
  threeQuarterShiftFactor:
      (json['three_quarter_shift_factor'] as num?)?.toDouble() ?? 0.38,
  noseOffsetX: (json['nose_offset_x'] as num?)?.toDouble() ?? 1.22,
  jawOffsetX: (json['jaw_offset_x'] as num?)?.toDouble() ?? 0.88,
  earCenterX: (json['ear_center_x'] as num?)?.toDouble() ?? -0.18,
);

Map<String, dynamic> _$LoomisGuideToJson(_LoomisGuide instance) =>
    <String, dynamic>{
      'view_type': _$LoomisViewTypeEnumMap[instance.viewType]!,
      'center_x': instance.centerX,
      'center_y': instance.centerY,
      'radius': instance.radius,
      'tilt_deg': instance.tiltDeg,
      'eye_line_factor': instance.eyeLineFactor,
      'nose_line_factor': instance.noseLineFactor,
      'chin_line_factor': instance.chinLineFactor,
      'jaw_width_factor': instance.jawWidthFactor,
      'facing_direction': instance.facingDirection,
      'three_quarter_shift_factor': instance.threeQuarterShiftFactor,
      'nose_offset_x': instance.noseOffsetX,
      'jaw_offset_x': instance.jawOffsetX,
      'ear_center_x': instance.earCenterX,
    };

const _$LoomisViewTypeEnumMap = {
  LoomisViewType.frontal: 'frontal',
  LoomisViewType.threeQuarter: 'threeQuarter',
  LoomisViewType.profile: 'profile',
};
