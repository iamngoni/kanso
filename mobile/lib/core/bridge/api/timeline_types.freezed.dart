// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'timeline_types.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TimelineEdit {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineEdit);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TimelineEdit()';
}


}

/// @nodoc
class $TimelineEditCopyWith<$Res>  {
$TimelineEditCopyWith(TimelineEdit _, $Res Function(TimelineEdit) __);
}


/// Adds pattern-matching-related methods to [TimelineEdit].
extension TimelineEditPatterns on TimelineEdit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TimelineEdit_Move value)?  move,TResult Function( TimelineEdit_Start value)?  start,TResult Function( TimelineEdit_End value)?  end,TResult Function( TimelineEdit_Set value)?  set_,TResult Function( TimelineEdit_Clear value)?  clear,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TimelineEdit_Move() when move != null:
return move(_that);case TimelineEdit_Start() when start != null:
return start(_that);case TimelineEdit_End() when end != null:
return end(_that);case TimelineEdit_Set() when set_ != null:
return set_(_that);case TimelineEdit_Clear() when clear != null:
return clear(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TimelineEdit_Move value)  move,required TResult Function( TimelineEdit_Start value)  start,required TResult Function( TimelineEdit_End value)  end,required TResult Function( TimelineEdit_Set value)  set_,required TResult Function( TimelineEdit_Clear value)  clear,}){
final _that = this;
switch (_that) {
case TimelineEdit_Move():
return move(_that);case TimelineEdit_Start():
return start(_that);case TimelineEdit_End():
return end(_that);case TimelineEdit_Set():
return set_(_that);case TimelineEdit_Clear():
return clear(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TimelineEdit_Move value)?  move,TResult? Function( TimelineEdit_Start value)?  start,TResult? Function( TimelineEdit_End value)?  end,TResult? Function( TimelineEdit_Set value)?  set_,TResult? Function( TimelineEdit_Clear value)?  clear,}){
final _that = this;
switch (_that) {
case TimelineEdit_Move() when move != null:
return move(_that);case TimelineEdit_Start() when start != null:
return start(_that);case TimelineEdit_End() when end != null:
return end(_that);case TimelineEdit_Set() when set_ != null:
return set_(_that);case TimelineEdit_Clear() when clear != null:
return clear(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int days)?  move,TResult Function( int day)?  start,TResult Function( int day)?  end,TResult Function( int day)?  set_,TResult Function()?  clear,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TimelineEdit_Move() when move != null:
return move(_that.days);case TimelineEdit_Start() when start != null:
return start(_that.day);case TimelineEdit_End() when end != null:
return end(_that.day);case TimelineEdit_Set() when set_ != null:
return set_(_that.day);case TimelineEdit_Clear() when clear != null:
return clear();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int days)  move,required TResult Function( int day)  start,required TResult Function( int day)  end,required TResult Function( int day)  set_,required TResult Function()  clear,}) {final _that = this;
switch (_that) {
case TimelineEdit_Move():
return move(_that.days);case TimelineEdit_Start():
return start(_that.day);case TimelineEdit_End():
return end(_that.day);case TimelineEdit_Set():
return set_(_that.day);case TimelineEdit_Clear():
return clear();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int days)?  move,TResult? Function( int day)?  start,TResult? Function( int day)?  end,TResult? Function( int day)?  set_,TResult? Function()?  clear,}) {final _that = this;
switch (_that) {
case TimelineEdit_Move() when move != null:
return move(_that.days);case TimelineEdit_Start() when start != null:
return start(_that.day);case TimelineEdit_End() when end != null:
return end(_that.day);case TimelineEdit_Set() when set_ != null:
return set_(_that.day);case TimelineEdit_Clear() when clear != null:
return clear();case _:
  return null;

}
}

}

/// @nodoc


class TimelineEdit_Move extends TimelineEdit {
  const TimelineEdit_Move({required this.days}): super._();
  

 final  int days;

/// Create a copy of TimelineEdit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineEdit_MoveCopyWith<TimelineEdit_Move> get copyWith => _$TimelineEdit_MoveCopyWithImpl<TimelineEdit_Move>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineEdit_Move&&(identical(other.days, days) || other.days == days));
}


@override
int get hashCode => Object.hash(runtimeType,days);

@override
String toString() {
  return 'TimelineEdit.move(days: $days)';
}


}

/// @nodoc
abstract mixin class $TimelineEdit_MoveCopyWith<$Res> implements $TimelineEditCopyWith<$Res> {
  factory $TimelineEdit_MoveCopyWith(TimelineEdit_Move value, $Res Function(TimelineEdit_Move) _then) = _$TimelineEdit_MoveCopyWithImpl;
@useResult
$Res call({
 int days
});




}
/// @nodoc
class _$TimelineEdit_MoveCopyWithImpl<$Res>
    implements $TimelineEdit_MoveCopyWith<$Res> {
  _$TimelineEdit_MoveCopyWithImpl(this._self, this._then);

  final TimelineEdit_Move _self;
  final $Res Function(TimelineEdit_Move) _then;

/// Create a copy of TimelineEdit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? days = null,}) {
  return _then(TimelineEdit_Move(
days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class TimelineEdit_Start extends TimelineEdit {
  const TimelineEdit_Start({required this.day}): super._();
  

 final  int day;

/// Create a copy of TimelineEdit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineEdit_StartCopyWith<TimelineEdit_Start> get copyWith => _$TimelineEdit_StartCopyWithImpl<TimelineEdit_Start>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineEdit_Start&&(identical(other.day, day) || other.day == day));
}


@override
int get hashCode => Object.hash(runtimeType,day);

@override
String toString() {
  return 'TimelineEdit.start(day: $day)';
}


}

/// @nodoc
abstract mixin class $TimelineEdit_StartCopyWith<$Res> implements $TimelineEditCopyWith<$Res> {
  factory $TimelineEdit_StartCopyWith(TimelineEdit_Start value, $Res Function(TimelineEdit_Start) _then) = _$TimelineEdit_StartCopyWithImpl;
@useResult
$Res call({
 int day
});




}
/// @nodoc
class _$TimelineEdit_StartCopyWithImpl<$Res>
    implements $TimelineEdit_StartCopyWith<$Res> {
  _$TimelineEdit_StartCopyWithImpl(this._self, this._then);

  final TimelineEdit_Start _self;
  final $Res Function(TimelineEdit_Start) _then;

/// Create a copy of TimelineEdit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? day = null,}) {
  return _then(TimelineEdit_Start(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class TimelineEdit_End extends TimelineEdit {
  const TimelineEdit_End({required this.day}): super._();
  

 final  int day;

/// Create a copy of TimelineEdit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineEdit_EndCopyWith<TimelineEdit_End> get copyWith => _$TimelineEdit_EndCopyWithImpl<TimelineEdit_End>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineEdit_End&&(identical(other.day, day) || other.day == day));
}


@override
int get hashCode => Object.hash(runtimeType,day);

@override
String toString() {
  return 'TimelineEdit.end(day: $day)';
}


}

/// @nodoc
abstract mixin class $TimelineEdit_EndCopyWith<$Res> implements $TimelineEditCopyWith<$Res> {
  factory $TimelineEdit_EndCopyWith(TimelineEdit_End value, $Res Function(TimelineEdit_End) _then) = _$TimelineEdit_EndCopyWithImpl;
@useResult
$Res call({
 int day
});




}
/// @nodoc
class _$TimelineEdit_EndCopyWithImpl<$Res>
    implements $TimelineEdit_EndCopyWith<$Res> {
  _$TimelineEdit_EndCopyWithImpl(this._self, this._then);

  final TimelineEdit_End _self;
  final $Res Function(TimelineEdit_End) _then;

/// Create a copy of TimelineEdit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? day = null,}) {
  return _then(TimelineEdit_End(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class TimelineEdit_Set extends TimelineEdit {
  const TimelineEdit_Set({required this.day}): super._();
  

 final  int day;

/// Create a copy of TimelineEdit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineEdit_SetCopyWith<TimelineEdit_Set> get copyWith => _$TimelineEdit_SetCopyWithImpl<TimelineEdit_Set>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineEdit_Set&&(identical(other.day, day) || other.day == day));
}


@override
int get hashCode => Object.hash(runtimeType,day);

@override
String toString() {
  return 'TimelineEdit.set_(day: $day)';
}


}

/// @nodoc
abstract mixin class $TimelineEdit_SetCopyWith<$Res> implements $TimelineEditCopyWith<$Res> {
  factory $TimelineEdit_SetCopyWith(TimelineEdit_Set value, $Res Function(TimelineEdit_Set) _then) = _$TimelineEdit_SetCopyWithImpl;
@useResult
$Res call({
 int day
});




}
/// @nodoc
class _$TimelineEdit_SetCopyWithImpl<$Res>
    implements $TimelineEdit_SetCopyWith<$Res> {
  _$TimelineEdit_SetCopyWithImpl(this._self, this._then);

  final TimelineEdit_Set _self;
  final $Res Function(TimelineEdit_Set) _then;

/// Create a copy of TimelineEdit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? day = null,}) {
  return _then(TimelineEdit_Set(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class TimelineEdit_Clear extends TimelineEdit {
  const TimelineEdit_Clear(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineEdit_Clear);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TimelineEdit.clear()';
}


}




/// @nodoc
mixin _$TimelineGroup {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineGroup);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TimelineGroup()';
}


}

/// @nodoc
class $TimelineGroupCopyWith<$Res>  {
$TimelineGroupCopyWith(TimelineGroup _, $Res Function(TimelineGroup) __);
}


/// Adds pattern-matching-related methods to [TimelineGroup].
extension TimelineGroupPatterns on TimelineGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TimelineGroup_None value)?  none,TResult Function( TimelineGroup_Parent value)?  parent,TResult Function( TimelineGroup_Property value)?  property,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TimelineGroup_None() when none != null:
return none(_that);case TimelineGroup_Parent() when parent != null:
return parent(_that);case TimelineGroup_Property() when property != null:
return property(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TimelineGroup_None value)  none,required TResult Function( TimelineGroup_Parent value)  parent,required TResult Function( TimelineGroup_Property value)  property,}){
final _that = this;
switch (_that) {
case TimelineGroup_None():
return none(_that);case TimelineGroup_Parent():
return parent(_that);case TimelineGroup_Property():
return property(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TimelineGroup_None value)?  none,TResult? Function( TimelineGroup_Parent value)?  parent,TResult? Function( TimelineGroup_Property value)?  property,}){
final _that = this;
switch (_that) {
case TimelineGroup_None() when none != null:
return none(_that);case TimelineGroup_Parent() when parent != null:
return parent(_that);case TimelineGroup_Property() when property != null:
return property(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  none,TResult Function()?  parent,TResult Function( String key)?  property,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TimelineGroup_None() when none != null:
return none();case TimelineGroup_Parent() when parent != null:
return parent();case TimelineGroup_Property() when property != null:
return property(_that.key);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  none,required TResult Function()  parent,required TResult Function( String key)  property,}) {final _that = this;
switch (_that) {
case TimelineGroup_None():
return none();case TimelineGroup_Parent():
return parent();case TimelineGroup_Property():
return property(_that.key);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  none,TResult? Function()?  parent,TResult? Function( String key)?  property,}) {final _that = this;
switch (_that) {
case TimelineGroup_None() when none != null:
return none();case TimelineGroup_Parent() when parent != null:
return parent();case TimelineGroup_Property() when property != null:
return property(_that.key);case _:
  return null;

}
}

}

/// @nodoc


class TimelineGroup_None extends TimelineGroup {
  const TimelineGroup_None(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineGroup_None);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TimelineGroup.none()';
}


}




/// @nodoc


class TimelineGroup_Parent extends TimelineGroup {
  const TimelineGroup_Parent(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineGroup_Parent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TimelineGroup.parent()';
}


}




/// @nodoc


class TimelineGroup_Property extends TimelineGroup {
  const TimelineGroup_Property({required this.key}): super._();
  

 final  String key;

/// Create a copy of TimelineGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineGroup_PropertyCopyWith<TimelineGroup_Property> get copyWith => _$TimelineGroup_PropertyCopyWithImpl<TimelineGroup_Property>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineGroup_Property&&(identical(other.key, key) || other.key == key));
}


@override
int get hashCode => Object.hash(runtimeType,key);

@override
String toString() {
  return 'TimelineGroup.property(key: $key)';
}


}

/// @nodoc
abstract mixin class $TimelineGroup_PropertyCopyWith<$Res> implements $TimelineGroupCopyWith<$Res> {
  factory $TimelineGroup_PropertyCopyWith(TimelineGroup_Property value, $Res Function(TimelineGroup_Property) _then) = _$TimelineGroup_PropertyCopyWithImpl;
@useResult
$Res call({
 String key
});




}
/// @nodoc
class _$TimelineGroup_PropertyCopyWithImpl<$Res>
    implements $TimelineGroup_PropertyCopyWith<$Res> {
  _$TimelineGroup_PropertyCopyWithImpl(this._self, this._then);

  final TimelineGroup_Property _self;
  final $Res Function(TimelineGroup_Property) _then;

/// Create a copy of TimelineGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,}) {
  return _then(TimelineGroup_Property(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
