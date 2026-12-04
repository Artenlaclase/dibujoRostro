// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'editor_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EditorState {

 LoomisGuide get guide; double get guideOpacity; double get guideStrokeWidth; EditorToolMode get mode; bool get ghostMode; List<DrawingStroke> get strokes; DrawingStroke? get activeStroke; int get strokeColorValue; double get strokeWidth;
/// Create a copy of EditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EditorStateCopyWith<EditorState> get copyWith => _$EditorStateCopyWithImpl<EditorState>(this as EditorState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditorState&&(identical(other.guide, guide) || other.guide == guide)&&(identical(other.guideOpacity, guideOpacity) || other.guideOpacity == guideOpacity)&&(identical(other.guideStrokeWidth, guideStrokeWidth) || other.guideStrokeWidth == guideStrokeWidth)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.ghostMode, ghostMode) || other.ghostMode == ghostMode)&&const DeepCollectionEquality().equals(other.strokes, strokes)&&(identical(other.activeStroke, activeStroke) || other.activeStroke == activeStroke)&&(identical(other.strokeColorValue, strokeColorValue) || other.strokeColorValue == strokeColorValue)&&(identical(other.strokeWidth, strokeWidth) || other.strokeWidth == strokeWidth));
}


@override
int get hashCode => Object.hash(runtimeType,guide,guideOpacity,guideStrokeWidth,mode,ghostMode,const DeepCollectionEquality().hash(strokes),activeStroke,strokeColorValue,strokeWidth);

@override
String toString() {
  return 'EditorState(guide: $guide, guideOpacity: $guideOpacity, guideStrokeWidth: $guideStrokeWidth, mode: $mode, ghostMode: $ghostMode, strokes: $strokes, activeStroke: $activeStroke, strokeColorValue: $strokeColorValue, strokeWidth: $strokeWidth)';
}


}

/// @nodoc
abstract mixin class $EditorStateCopyWith<$Res>  {
  factory $EditorStateCopyWith(EditorState value, $Res Function(EditorState) _then) = _$EditorStateCopyWithImpl;
@useResult
$Res call({
 LoomisGuide guide, double guideOpacity, double guideStrokeWidth, EditorToolMode mode, bool ghostMode, List<DrawingStroke> strokes, DrawingStroke? activeStroke, int strokeColorValue, double strokeWidth
});


$LoomisGuideCopyWith<$Res> get guide;

}
/// @nodoc
class _$EditorStateCopyWithImpl<$Res>
    implements $EditorStateCopyWith<$Res> {
  _$EditorStateCopyWithImpl(this._self, this._then);

  final EditorState _self;
  final $Res Function(EditorState) _then;

/// Create a copy of EditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? guide = null,Object? guideOpacity = null,Object? guideStrokeWidth = null,Object? mode = null,Object? ghostMode = null,Object? strokes = null,Object? activeStroke = freezed,Object? strokeColorValue = null,Object? strokeWidth = null,}) {
  return _then(_self.copyWith(
guide: null == guide ? _self.guide : guide // ignore: cast_nullable_to_non_nullable
as LoomisGuide,guideOpacity: null == guideOpacity ? _self.guideOpacity : guideOpacity // ignore: cast_nullable_to_non_nullable
as double,guideStrokeWidth: null == guideStrokeWidth ? _self.guideStrokeWidth : guideStrokeWidth // ignore: cast_nullable_to_non_nullable
as double,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as EditorToolMode,ghostMode: null == ghostMode ? _self.ghostMode : ghostMode // ignore: cast_nullable_to_non_nullable
as bool,strokes: null == strokes ? _self.strokes : strokes // ignore: cast_nullable_to_non_nullable
as List<DrawingStroke>,activeStroke: freezed == activeStroke ? _self.activeStroke : activeStroke // ignore: cast_nullable_to_non_nullable
as DrawingStroke?,strokeColorValue: null == strokeColorValue ? _self.strokeColorValue : strokeColorValue // ignore: cast_nullable_to_non_nullable
as int,strokeWidth: null == strokeWidth ? _self.strokeWidth : strokeWidth // ignore: cast_nullable_to_non_nullable
as double,
  ));
}
/// Create a copy of EditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LoomisGuideCopyWith<$Res> get guide {
  
  return $LoomisGuideCopyWith<$Res>(_self.guide, (value) {
    return _then(_self.copyWith(guide: value));
  });
}
}


/// Adds pattern-matching-related methods to [EditorState].
extension EditorStatePatterns on EditorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EditorState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EditorState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EditorState value)  $default,){
final _that = this;
switch (_that) {
case _EditorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EditorState value)?  $default,){
final _that = this;
switch (_that) {
case _EditorState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LoomisGuide guide,  double guideOpacity,  double guideStrokeWidth,  EditorToolMode mode,  bool ghostMode,  List<DrawingStroke> strokes,  DrawingStroke? activeStroke,  int strokeColorValue,  double strokeWidth)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EditorState() when $default != null:
return $default(_that.guide,_that.guideOpacity,_that.guideStrokeWidth,_that.mode,_that.ghostMode,_that.strokes,_that.activeStroke,_that.strokeColorValue,_that.strokeWidth);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LoomisGuide guide,  double guideOpacity,  double guideStrokeWidth,  EditorToolMode mode,  bool ghostMode,  List<DrawingStroke> strokes,  DrawingStroke? activeStroke,  int strokeColorValue,  double strokeWidth)  $default,) {final _that = this;
switch (_that) {
case _EditorState():
return $default(_that.guide,_that.guideOpacity,_that.guideStrokeWidth,_that.mode,_that.ghostMode,_that.strokes,_that.activeStroke,_that.strokeColorValue,_that.strokeWidth);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LoomisGuide guide,  double guideOpacity,  double guideStrokeWidth,  EditorToolMode mode,  bool ghostMode,  List<DrawingStroke> strokes,  DrawingStroke? activeStroke,  int strokeColorValue,  double strokeWidth)?  $default,) {final _that = this;
switch (_that) {
case _EditorState() when $default != null:
return $default(_that.guide,_that.guideOpacity,_that.guideStrokeWidth,_that.mode,_that.ghostMode,_that.strokes,_that.activeStroke,_that.strokeColorValue,_that.strokeWidth);case _:
  return null;

}
}

}

/// @nodoc


class _EditorState extends EditorState {
  const _EditorState({this.guide = const LoomisGuide(), this.guideOpacity = 1.0, this.guideStrokeWidth = 1.5, this.mode = EditorToolMode.moveGuide, this.ghostMode = false, final  List<DrawingStroke> strokes = const <DrawingStroke>[], this.activeStroke, this.strokeColorValue = 0xFFFFFFFF, this.strokeWidth = 3.0}): _strokes = strokes,super._();
  

@override@JsonKey() final  LoomisGuide guide;
@override@JsonKey() final  double guideOpacity;
@override@JsonKey() final  double guideStrokeWidth;
@override@JsonKey() final  EditorToolMode mode;
@override@JsonKey() final  bool ghostMode;
 final  List<DrawingStroke> _strokes;
@override@JsonKey() List<DrawingStroke> get strokes {
  if (_strokes is EqualUnmodifiableListView) return _strokes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_strokes);
}

@override final  DrawingStroke? activeStroke;
@override@JsonKey() final  int strokeColorValue;
@override@JsonKey() final  double strokeWidth;

/// Create a copy of EditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EditorStateCopyWith<_EditorState> get copyWith => __$EditorStateCopyWithImpl<_EditorState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EditorState&&(identical(other.guide, guide) || other.guide == guide)&&(identical(other.guideOpacity, guideOpacity) || other.guideOpacity == guideOpacity)&&(identical(other.guideStrokeWidth, guideStrokeWidth) || other.guideStrokeWidth == guideStrokeWidth)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.ghostMode, ghostMode) || other.ghostMode == ghostMode)&&const DeepCollectionEquality().equals(other._strokes, _strokes)&&(identical(other.activeStroke, activeStroke) || other.activeStroke == activeStroke)&&(identical(other.strokeColorValue, strokeColorValue) || other.strokeColorValue == strokeColorValue)&&(identical(other.strokeWidth, strokeWidth) || other.strokeWidth == strokeWidth));
}


@override
int get hashCode => Object.hash(runtimeType,guide,guideOpacity,guideStrokeWidth,mode,ghostMode,const DeepCollectionEquality().hash(_strokes),activeStroke,strokeColorValue,strokeWidth);

@override
String toString() {
  return 'EditorState(guide: $guide, guideOpacity: $guideOpacity, guideStrokeWidth: $guideStrokeWidth, mode: $mode, ghostMode: $ghostMode, strokes: $strokes, activeStroke: $activeStroke, strokeColorValue: $strokeColorValue, strokeWidth: $strokeWidth)';
}


}

/// @nodoc
abstract mixin class _$EditorStateCopyWith<$Res> implements $EditorStateCopyWith<$Res> {
  factory _$EditorStateCopyWith(_EditorState value, $Res Function(_EditorState) _then) = __$EditorStateCopyWithImpl;
@override @useResult
$Res call({
 LoomisGuide guide, double guideOpacity, double guideStrokeWidth, EditorToolMode mode, bool ghostMode, List<DrawingStroke> strokes, DrawingStroke? activeStroke, int strokeColorValue, double strokeWidth
});


@override $LoomisGuideCopyWith<$Res> get guide;

}
/// @nodoc
class __$EditorStateCopyWithImpl<$Res>
    implements _$EditorStateCopyWith<$Res> {
  __$EditorStateCopyWithImpl(this._self, this._then);

  final _EditorState _self;
  final $Res Function(_EditorState) _then;

/// Create a copy of EditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? guide = null,Object? guideOpacity = null,Object? guideStrokeWidth = null,Object? mode = null,Object? ghostMode = null,Object? strokes = null,Object? activeStroke = freezed,Object? strokeColorValue = null,Object? strokeWidth = null,}) {
  return _then(_EditorState(
guide: null == guide ? _self.guide : guide // ignore: cast_nullable_to_non_nullable
as LoomisGuide,guideOpacity: null == guideOpacity ? _self.guideOpacity : guideOpacity // ignore: cast_nullable_to_non_nullable
as double,guideStrokeWidth: null == guideStrokeWidth ? _self.guideStrokeWidth : guideStrokeWidth // ignore: cast_nullable_to_non_nullable
as double,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as EditorToolMode,ghostMode: null == ghostMode ? _self.ghostMode : ghostMode // ignore: cast_nullable_to_non_nullable
as bool,strokes: null == strokes ? _self._strokes : strokes // ignore: cast_nullable_to_non_nullable
as List<DrawingStroke>,activeStroke: freezed == activeStroke ? _self.activeStroke : activeStroke // ignore: cast_nullable_to_non_nullable
as DrawingStroke?,strokeColorValue: null == strokeColorValue ? _self.strokeColorValue : strokeColorValue // ignore: cast_nullable_to_non_nullable
as int,strokeWidth: null == strokeWidth ? _self.strokeWidth : strokeWidth // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of EditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LoomisGuideCopyWith<$Res> get guide {
  
  return $LoomisGuideCopyWith<$Res>(_self.guide, (value) {
    return _then(_self.copyWith(guide: value));
  });
}
}

// dart format on
