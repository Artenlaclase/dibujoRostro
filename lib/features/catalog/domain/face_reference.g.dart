// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_reference.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FaceReference _$FaceReferenceFromJson(Map<String, dynamic> json) =>
    _FaceReference(
      id: json['id'] as String,
      category: $enumDecode(_$FaceCategoryEnumMap, json['category']),
      angle: $enumDecode(_$FaceAngleEnumMap, json['angle']),
      label: json['label'] as String,
      imageUrl: json['image_url'] as String?,
      localPath: json['local_path'] as String?,
      isUserUploaded: json['is_user_uploaded'] as bool? ?? false,
    );

Map<String, dynamic> _$FaceReferenceToJson(_FaceReference instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': _$FaceCategoryEnumMap[instance.category]!,
      'angle': _$FaceAngleEnumMap[instance.angle]!,
      'label': instance.label,
      'image_url': instance.imageUrl,
      'local_path': instance.localPath,
      'is_user_uploaded': instance.isUserUploaded,
    };

const _$FaceCategoryEnumMap = {
  FaceCategory.woman: 'woman',
  FaceCategory.man: 'man',
  FaceCategory.child: 'child',
};

const _$FaceAngleEnumMap = {
  FaceAngle.frontal: 'frontal',
  FaceAngle.threeQuarter: 'threeQuarter',
  FaceAngle.profile: 'profile',
};
