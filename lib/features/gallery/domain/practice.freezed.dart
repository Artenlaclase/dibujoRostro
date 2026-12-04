// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'practice.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Practice {

 String get id; String get faceLabel; DateTime get createdAt; String get imagePath;
/// Create a copy of Practice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PracticeCopyWith<Practice> get copyWith => _$PracticeCopyWithImpl<Practice>(this as Practice, _$identity);

  /// Serializes this Practice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Practice&&(identical(other.id, id) || other.id == id)&&(identical(other.faceLabel, faceLabel) || other.faceLabel == faceLabel)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,faceLabel,createdAt,imagePath);

@override
String toString() {
  return 'Practice(id: $id, faceLabel: $faceLabel, createdAt: $createdAt, imagePath: $imagePath)';
}


}

/// @nodoc
abstract mixin class $PracticeCopyWith<$Res>  {
  factory $PracticeCopyWith(Practice value, $Res Function(Practice) _then) = _$PracticeCopyWithImpl;
@useResult
$Res call({
 String id, String faceLabel, DateTime createdAt, String imagePath
});




}
/// @nodoc
class _$PracticeCopyWithImpl<$Res>
    implements $PracticeCopyWith<$Res> {
  _$PracticeCopyWithImpl(this._self, this._then);

  final Practice _self;
  final $Res Function(Practice) _then;

/// Create a copy of Practice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? faceLabel = null,Object? createdAt = null,Object? imagePath = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,faceLabel: null == faceLabel ? _self.faceLabel : faceLabel // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,imagePath: null == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Practice].
extension PracticePatterns on Practice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Practice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Practice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Practice value)  $default,){
final _that = this;
switch (_that) {
case _Practice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Practice value)?  $default,){
final _that = this;
switch (_that) {
case _Practice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String faceLabel,  DateTime createdAt,  String imagePath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Practice() when $default != null:
return $default(_that.id,_that.faceLabel,_that.createdAt,_that.imagePath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String faceLabel,  DateTime createdAt,  String imagePath)  $default,) {final _that = this;
switch (_that) {
case _Practice():
return $default(_that.id,_that.faceLabel,_that.createdAt,_that.imagePath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String faceLabel,  DateTime createdAt,  String imagePath)?  $default,) {final _that = this;
switch (_that) {
case _Practice() when $default != null:
return $default(_that.id,_that.faceLabel,_that.createdAt,_that.imagePath);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Practice implements Practice {
  const _Practice({required this.id, required this.faceLabel, required this.createdAt, required this.imagePath});
  factory _Practice.fromJson(Map<String, dynamic> json) => _$PracticeFromJson(json);

@override final  String id;
@override final  String faceLabel;
@override final  DateTime createdAt;
@override final  String imagePath;

/// Create a copy of Practice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PracticeCopyWith<_Practice> get copyWith => __$PracticeCopyWithImpl<_Practice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PracticeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Practice&&(identical(other.id, id) || other.id == id)&&(identical(other.faceLabel, faceLabel) || other.faceLabel == faceLabel)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,faceLabel,createdAt,imagePath);

@override
String toString() {
  return 'Practice(id: $id, faceLabel: $faceLabel, createdAt: $createdAt, imagePath: $imagePath)';
}


}

/// @nodoc
abstract mixin class _$PracticeCopyWith<$Res> implements $PracticeCopyWith<$Res> {
  factory _$PracticeCopyWith(_Practice value, $Res Function(_Practice) _then) = __$PracticeCopyWithImpl;
@override @useResult
$Res call({
 String id, String faceLabel, DateTime createdAt, String imagePath
});




}
/// @nodoc
class __$PracticeCopyWithImpl<$Res>
    implements _$PracticeCopyWith<$Res> {
  __$PracticeCopyWithImpl(this._self, this._then);

  final _Practice _self;
  final $Res Function(_Practice) _then;

/// Create a copy of Practice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? faceLabel = null,Object? createdAt = null,Object? imagePath = null,}) {
  return _then(_Practice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,faceLabel: null == faceLabel ? _self.faceLabel : faceLabel // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,imagePath: null == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
