// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'face_reference.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FaceReference {

 String get id; FaceCategory get category; FaceAngle get angle; String get label; String? get imageUrl; String? get localPath; bool get isUserUploaded;
/// Create a copy of FaceReference
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FaceReferenceCopyWith<FaceReference> get copyWith => _$FaceReferenceCopyWithImpl<FaceReference>(this as FaceReference, _$identity);

  /// Serializes this FaceReference to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FaceReference&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.angle, angle) || other.angle == angle)&&(identical(other.label, label) || other.label == label)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.localPath, localPath) || other.localPath == localPath)&&(identical(other.isUserUploaded, isUserUploaded) || other.isUserUploaded == isUserUploaded));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,category,angle,label,imageUrl,localPath,isUserUploaded);

@override
String toString() {
  return 'FaceReference(id: $id, category: $category, angle: $angle, label: $label, imageUrl: $imageUrl, localPath: $localPath, isUserUploaded: $isUserUploaded)';
}


}

/// @nodoc
abstract mixin class $FaceReferenceCopyWith<$Res>  {
  factory $FaceReferenceCopyWith(FaceReference value, $Res Function(FaceReference) _then) = _$FaceReferenceCopyWithImpl;
@useResult
$Res call({
 String id, FaceCategory category, FaceAngle angle, String label, String? imageUrl, String? localPath, bool isUserUploaded
});




}
/// @nodoc
class _$FaceReferenceCopyWithImpl<$Res>
    implements $FaceReferenceCopyWith<$Res> {
  _$FaceReferenceCopyWithImpl(this._self, this._then);

  final FaceReference _self;
  final $Res Function(FaceReference) _then;

/// Create a copy of FaceReference
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? category = null,Object? angle = null,Object? label = null,Object? imageUrl = freezed,Object? localPath = freezed,Object? isUserUploaded = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as FaceCategory,angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as FaceAngle,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,localPath: freezed == localPath ? _self.localPath : localPath // ignore: cast_nullable_to_non_nullable
as String?,isUserUploaded: null == isUserUploaded ? _self.isUserUploaded : isUserUploaded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FaceReference].
extension FaceReferencePatterns on FaceReference {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FaceReference value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FaceReference() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FaceReference value)  $default,){
final _that = this;
switch (_that) {
case _FaceReference():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FaceReference value)?  $default,){
final _that = this;
switch (_that) {
case _FaceReference() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  FaceCategory category,  FaceAngle angle,  String label,  String? imageUrl,  String? localPath,  bool isUserUploaded)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FaceReference() when $default != null:
return $default(_that.id,_that.category,_that.angle,_that.label,_that.imageUrl,_that.localPath,_that.isUserUploaded);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  FaceCategory category,  FaceAngle angle,  String label,  String? imageUrl,  String? localPath,  bool isUserUploaded)  $default,) {final _that = this;
switch (_that) {
case _FaceReference():
return $default(_that.id,_that.category,_that.angle,_that.label,_that.imageUrl,_that.localPath,_that.isUserUploaded);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  FaceCategory category,  FaceAngle angle,  String label,  String? imageUrl,  String? localPath,  bool isUserUploaded)?  $default,) {final _that = this;
switch (_that) {
case _FaceReference() when $default != null:
return $default(_that.id,_that.category,_that.angle,_that.label,_that.imageUrl,_that.localPath,_that.isUserUploaded);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FaceReference implements FaceReference {
  const _FaceReference({required this.id, required this.category, required this.angle, required this.label, this.imageUrl, this.localPath, this.isUserUploaded = false});
  factory _FaceReference.fromJson(Map<String, dynamic> json) => _$FaceReferenceFromJson(json);

@override final  String id;
@override final  FaceCategory category;
@override final  FaceAngle angle;
@override final  String label;
@override final  String? imageUrl;
@override final  String? localPath;
@override@JsonKey() final  bool isUserUploaded;

/// Create a copy of FaceReference
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FaceReferenceCopyWith<_FaceReference> get copyWith => __$FaceReferenceCopyWithImpl<_FaceReference>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FaceReferenceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FaceReference&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.angle, angle) || other.angle == angle)&&(identical(other.label, label) || other.label == label)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.localPath, localPath) || other.localPath == localPath)&&(identical(other.isUserUploaded, isUserUploaded) || other.isUserUploaded == isUserUploaded));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,category,angle,label,imageUrl,localPath,isUserUploaded);

@override
String toString() {
  return 'FaceReference(id: $id, category: $category, angle: $angle, label: $label, imageUrl: $imageUrl, localPath: $localPath, isUserUploaded: $isUserUploaded)';
}


}

/// @nodoc
abstract mixin class _$FaceReferenceCopyWith<$Res> implements $FaceReferenceCopyWith<$Res> {
  factory _$FaceReferenceCopyWith(_FaceReference value, $Res Function(_FaceReference) _then) = __$FaceReferenceCopyWithImpl;
@override @useResult
$Res call({
 String id, FaceCategory category, FaceAngle angle, String label, String? imageUrl, String? localPath, bool isUserUploaded
});




}
/// @nodoc
class __$FaceReferenceCopyWithImpl<$Res>
    implements _$FaceReferenceCopyWith<$Res> {
  __$FaceReferenceCopyWithImpl(this._self, this._then);

  final _FaceReference _self;
  final $Res Function(_FaceReference) _then;

/// Create a copy of FaceReference
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? category = null,Object? angle = null,Object? label = null,Object? imageUrl = freezed,Object? localPath = freezed,Object? isUserUploaded = null,}) {
  return _then(_FaceReference(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as FaceCategory,angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as FaceAngle,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,localPath: freezed == localPath ? _self.localPath : localPath // ignore: cast_nullable_to_non_nullable
as String?,isUserUploaded: null == isUserUploaded ? _self.isUserUploaded : isUserUploaded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
