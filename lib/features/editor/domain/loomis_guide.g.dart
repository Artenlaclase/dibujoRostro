// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loomis_guide.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LoomisGuide _$LoomisGuideFromJson(Map<String, dynamic> json) => _LoomisGuide(
  centerX: (json['center_x'] as num?)?.toDouble() ?? 0.5,
  centerY: (json['center_y'] as num?)?.toDouble() ?? 0.42,
  radius: (json['radius'] as num?)?.toDouble() ?? 0.24,
  tiltDeg: (json['tilt_deg'] as num?)?.toDouble() ?? 0.0,
  eyeLineFactor: (json['eye_line_factor'] as num?)?.toDouble() ?? 0.22,
  noseLineFactor: (json['nose_line_factor'] as num?)?.toDouble() ?? 0.66,
  chinLineFactor: (json['chin_line_factor'] as num?)?.toDouble() ?? 1.32,
  jawWidthFactor: (json['jaw_width_factor'] as num?)?.toDouble() ?? 0.78,
);

Map<String, dynamic> _$LoomisGuideToJson(_LoomisGuide instance) =>
    <String, dynamic>{
      'center_x': instance.centerX,
      'center_y': instance.centerY,
      'radius': instance.radius,
      'tilt_deg': instance.tiltDeg,
      'eye_line_factor': instance.eyeLineFactor,
      'nose_line_factor': instance.noseLineFactor,
      'chin_line_factor': instance.chinLineFactor,
      'jaw_width_factor': instance.jawWidthFactor,
    };
