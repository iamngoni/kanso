// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'timeline_drag.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TimelineDrag {

 String get noteId; TimelineGrab get grab; int get delta;
/// Create a copy of TimelineDrag
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineDragCopyWith<TimelineDrag> get copyWith => _$TimelineDragCopyWithImpl<TimelineDrag>(this as TimelineDrag, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineDrag&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.grab, grab) || other.grab == grab)&&(identical(other.delta, delta) || other.delta == delta));
}


@override
int get hashCode => Object.hash(runtimeType,noteId,grab,delta);

@override
String toString() {
  return 'TimelineDrag(noteId: $noteId, grab: $grab, delta: $delta)';
}


}

/// @nodoc
abstract mixin class $TimelineDragCopyWith<$Res>  {
  factory $TimelineDragCopyWith(TimelineDrag value, $Res Function(TimelineDrag) _then) = _$TimelineDragCopyWithImpl;
@useResult
$Res call({
 String noteId, TimelineGrab grab, int delta
});




}
/// @nodoc
class _$TimelineDragCopyWithImpl<$Res>
    implements $TimelineDragCopyWith<$Res> {
  _$TimelineDragCopyWithImpl(this._self, this._then);

  final TimelineDrag _self;
  final $Res Function(TimelineDrag) _then;

/// Create a copy of TimelineDrag
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? noteId = null,Object? grab = null,Object? delta = null,}) {
  return _then(_self.copyWith(
noteId: null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,grab: null == grab ? _self.grab : grab // ignore: cast_nullable_to_non_nullable
as TimelineGrab,delta: null == delta ? _self.delta : delta // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TimelineDrag].
extension TimelineDragPatterns on TimelineDrag {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimelineDrag value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimelineDrag() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimelineDrag value)  $default,){
final _that = this;
switch (_that) {
case _TimelineDrag():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimelineDrag value)?  $default,){
final _that = this;
switch (_that) {
case _TimelineDrag() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String noteId,  TimelineGrab grab,  int delta)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimelineDrag() when $default != null:
return $default(_that.noteId,_that.grab,_that.delta);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String noteId,  TimelineGrab grab,  int delta)  $default,) {final _that = this;
switch (_that) {
case _TimelineDrag():
return $default(_that.noteId,_that.grab,_that.delta);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String noteId,  TimelineGrab grab,  int delta)?  $default,) {final _that = this;
switch (_that) {
case _TimelineDrag() when $default != null:
return $default(_that.noteId,_that.grab,_that.delta);case _:
  return null;

}
}

}

/// @nodoc


class _TimelineDrag implements TimelineDrag {
  const _TimelineDrag({required this.noteId, required this.grab, required this.delta});
  

@override final  String noteId;
@override final  TimelineGrab grab;
@override final  int delta;

/// Create a copy of TimelineDrag
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimelineDragCopyWith<_TimelineDrag> get copyWith => __$TimelineDragCopyWithImpl<_TimelineDrag>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimelineDrag&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.grab, grab) || other.grab == grab)&&(identical(other.delta, delta) || other.delta == delta));
}


@override
int get hashCode => Object.hash(runtimeType,noteId,grab,delta);

@override
String toString() {
  return 'TimelineDrag(noteId: $noteId, grab: $grab, delta: $delta)';
}


}

/// @nodoc
abstract mixin class _$TimelineDragCopyWith<$Res> implements $TimelineDragCopyWith<$Res> {
  factory _$TimelineDragCopyWith(_TimelineDrag value, $Res Function(_TimelineDrag) _then) = __$TimelineDragCopyWithImpl;
@override @useResult
$Res call({
 String noteId, TimelineGrab grab, int delta
});




}
/// @nodoc
class __$TimelineDragCopyWithImpl<$Res>
    implements _$TimelineDragCopyWith<$Res> {
  __$TimelineDragCopyWithImpl(this._self, this._then);

  final _TimelineDrag _self;
  final $Res Function(_TimelineDrag) _then;

/// Create a copy of TimelineDrag
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? noteId = null,Object? grab = null,Object? delta = null,}) {
  return _then(_TimelineDrag(
noteId: null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,grab: null == grab ? _self.grab : grab // ignore: cast_nullable_to_non_nullable
as TimelineGrab,delta: null == delta ? _self.delta : delta // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
