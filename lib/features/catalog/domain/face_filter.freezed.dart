// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'face_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FaceFilter {

 FaceCategory? get category; FaceAngle? get angle;
/// Create a copy of FaceFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FaceFilterCopyWith<FaceFilter> get copyWith => _$FaceFilterCopyWithImpl<FaceFilter>(this as FaceFilter, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FaceFilter&&(identical(other.category, category) || other.category == category)&&(identical(other.angle, angle) || other.angle == angle));
}


@override
int get hashCode => Object.hash(runtimeType,category,angle);

@override
String toString() {
  return 'FaceFilter(category: $category, angle: $angle)';
}


}

/// @nodoc
abstract mixin class $FaceFilterCopyWith<$Res>  {
  factory $FaceFilterCopyWith(FaceFilter value, $Res Function(FaceFilter) _then) = _$FaceFilterCopyWithImpl;
@useResult
$Res call({
 FaceCategory? category, FaceAngle? angle
});




}
/// @nodoc
class _$FaceFilterCopyWithImpl<$Res>
    implements $FaceFilterCopyWith<$Res> {
  _$FaceFilterCopyWithImpl(this._self, this._then);

  final FaceFilter _self;
  final $Res Function(FaceFilter) _then;

/// Create a copy of FaceFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? category = freezed,Object? angle = freezed,}) {
  return _then(_self.copyWith(
category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as FaceCategory?,angle: freezed == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as FaceAngle?,
  ));
}

}


/// Adds pattern-matching-related methods to [FaceFilter].
extension FaceFilterPatterns on FaceFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FaceFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FaceFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FaceFilter value)  $default,){
final _that = this;
switch (_that) {
case _FaceFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FaceFilter value)?  $default,){
final _that = this;
switch (_that) {
case _FaceFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( FaceCategory? category,  FaceAngle? angle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FaceFilter() when $default != null:
return $default(_that.category,_that.angle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( FaceCategory? category,  FaceAngle? angle)  $default,) {final _that = this;
switch (_that) {
case _FaceFilter():
return $default(_that.category,_that.angle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( FaceCategory? category,  FaceAngle? angle)?  $default,) {final _that = this;
switch (_that) {
case _FaceFilter() when $default != null:
return $default(_that.category,_that.angle);case _:
  return null;

}
}

}

/// @nodoc


class _FaceFilter extends FaceFilter {
  const _FaceFilter({this.category, this.angle}): super._();
  

@override final  FaceCategory? category;
@override final  FaceAngle? angle;

/// Create a copy of FaceFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FaceFilterCopyWith<_FaceFilter> get copyWith => __$FaceFilterCopyWithImpl<_FaceFilter>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FaceFilter&&(identical(other.category, category) || other.category == category)&&(identical(other.angle, angle) || other.angle == angle));
}


@override
int get hashCode => Object.hash(runtimeType,category,angle);

@override
String toString() {
  return 'FaceFilter(category: $category, angle: $angle)';
}


}

/// @nodoc
abstract mixin class _$FaceFilterCopyWith<$Res> implements $FaceFilterCopyWith<$Res> {
  factory _$FaceFilterCopyWith(_FaceFilter value, $Res Function(_FaceFilter) _then) = __$FaceFilterCopyWithImpl;
@override @useResult
$Res call({
 FaceCategory? category, FaceAngle? angle
});




}
/// @nodoc
class __$FaceFilterCopyWithImpl<$Res>
    implements _$FaceFilterCopyWith<$Res> {
  __$FaceFilterCopyWithImpl(this._self, this._then);

  final _FaceFilter _self;
  final $Res Function(_FaceFilter) _then;

/// Create a copy of FaceFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? category = freezed,Object? angle = freezed,}) {
  return _then(_FaceFilter(
category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as FaceCategory?,angle: freezed == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as FaceAngle?,
  ));
}


}

// dart format on
