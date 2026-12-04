// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'practice.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Practice _$PracticeFromJson(Map<String, dynamic> json) => _Practice(
  id: json['id'] as String,
  faceLabel: json['face_label'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  imagePath: json['image_path'] as String,
);

Map<String, dynamic> _$PracticeToJson(_Practice instance) => <String, dynamic>{
  'id': instance.id,
  'face_label': instance.faceLabel,
  'created_at': instance.createdAt.toIso8601String(),
  'image_path': instance.imagePath,
};
