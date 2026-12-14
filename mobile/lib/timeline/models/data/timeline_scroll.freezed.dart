// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'timeline_scroll.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TimelineScroll {

 int get day; double get align; int get serial;
/// Create a copy of TimelineScroll
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineScrollCopyWith<TimelineScroll> get copyWith => _$TimelineScrollCopyWithImpl<TimelineScroll>(this as TimelineScroll, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineScroll&&(identical(other.day, day) || other.day == day)&&(identical(other.align, align) || other.align == align)&&(identical(other.serial, serial) || other.serial == serial));
}


@override
int get hashCode => Object.hash(runtimeType,day,align,serial);

@override
String toString() {
  return 'TimelineScroll(day: $day, align: $align, serial: $serial)';
}


}

/// @nodoc
abstract mixin class $TimelineScrollCopyWith<$Res>  {
  factory $TimelineScrollCopyWith(TimelineScroll value, $Res Function(TimelineScroll) _then) = _$TimelineScrollCopyWithImpl;
@useResult
$Res call({
 int day, double align, int serial
});




}
/// @nodoc
class _$TimelineScrollCopyWithImpl<$Res>
    implements $TimelineScrollCopyWith<$Res> {
  _$TimelineScrollCopyWithImpl(this._self, this._then);

  final TimelineScroll _self;
  final $Res Function(TimelineScroll) _then;

/// Create a copy of TimelineScroll
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? align = null,Object? serial = null,}) {
  return _then(_self.copyWith(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,align: null == align ? _self.align : align // ignore: cast_nullable_to_non_nullable
as double,serial: null == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TimelineScroll].
extension TimelineScrollPatterns on TimelineScroll {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimelineScroll value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimelineScroll() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimelineScroll value)  $default,){
final _that = this;
switch (_that) {
case _TimelineScroll():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimelineScroll value)?  $default,){
final _that = this;
switch (_that) {
case _TimelineScroll() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int day,  double align,  int serial)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimelineScroll() when $default != null:
return $default(_that.day,_that.align,_that.serial);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int day,  double align,  int serial)  $default,) {final _that = this;
switch (_that) {
case _TimelineScroll():
return $default(_that.day,_that.align,_that.serial);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int day,  double align,  int serial)?  $default,) {final _that = this;
switch (_that) {
case _TimelineScroll() when $default != null:
return $default(_that.day,_that.align,_that.serial);case _:
  return null;

}
}

}

/// @nodoc


class _TimelineScroll implements TimelineScroll {
  const _TimelineScroll({required this.day, required this.align, required this.serial});
  

@override final  int day;
@override final  double align;
@override final  int serial;

/// Create a copy of TimelineScroll
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimelineScrollCopyWith<_TimelineScroll> get copyWith => __$TimelineScrollCopyWithImpl<_TimelineScroll>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimelineScroll&&(identical(other.day, day) || other.day == day)&&(identical(other.align, align) || other.align == align)&&(identical(other.serial, serial) || other.serial == serial));
}


@override
int get hashCode => Object.hash(runtimeType,day,align,serial);

@override
String toString() {
  return 'TimelineScroll(day: $day, align: $align, serial: $serial)';
}


}

/// @nodoc
abstract mixin class _$TimelineScrollCopyWith<$Res> implements $TimelineScrollCopyWith<$Res> {
  factory _$TimelineScrollCopyWith(_TimelineScroll value, $Res Function(_TimelineScroll) _then) = __$TimelineScrollCopyWithImpl;
@override @useResult
$Res call({
 int day, double align, int serial
});




}
/// @nodoc
class __$TimelineScrollCopyWithImpl<$Res>
    implements _$TimelineScrollCopyWith<$Res> {
  __$TimelineScrollCopyWithImpl(this._self, this._then);

  final _TimelineScroll _self;
  final $Res Function(_TimelineScroll) _then;

/// Create a copy of TimelineScroll
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? align = null,Object? serial = null,}) {
  return _then(_TimelineScroll(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,align: null == align ? _self.align : align // ignore: cast_nullable_to_non_nullable
as double,serial: null == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
