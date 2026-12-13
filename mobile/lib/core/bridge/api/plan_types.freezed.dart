// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plan_types.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlanPick {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanPick);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PlanPick()';
}


}

/// @nodoc
class $PlanPickCopyWith<$Res>  {
$PlanPickCopyWith(PlanPick _, $Res Function(PlanPick) __);
}


/// Adds pattern-matching-related methods to [PlanPick].
extension PlanPickPatterns on PlanPick {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PlanPick_Unset value)?  unset,TResult Function( PlanPick_Key value)?  key,TResult Function( PlanPick_New value)?  new_,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PlanPick_Unset() when unset != null:
return unset(_that);case PlanPick_Key() when key != null:
return key(_that);case PlanPick_New() when new_ != null:
return new_(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PlanPick_Unset value)  unset,required TResult Function( PlanPick_Key value)  key,required TResult Function( PlanPick_New value)  new_,}){
final _that = this;
switch (_that) {
case PlanPick_Unset():
return unset(_that);case PlanPick_Key():
return key(_that);case PlanPick_New():
return new_(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PlanPick_Unset value)?  unset,TResult? Function( PlanPick_Key value)?  key,TResult? Function( PlanPick_New value)?  new_,}){
final _that = this;
switch (_that) {
case PlanPick_Unset() when unset != null:
return unset(_that);case PlanPick_Key() when key != null:
return key(_that);case PlanPick_New() when new_ != null:
return new_(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  unset,TResult Function( String key)?  key,TResult Function()?  new_,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PlanPick_Unset() when unset != null:
return unset();case PlanPick_Key() when key != null:
return key(_that.key);case PlanPick_New() when new_ != null:
return new_();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  unset,required TResult Function( String key)  key,required TResult Function()  new_,}) {final _that = this;
switch (_that) {
case PlanPick_Unset():
return unset();case PlanPick_Key():
return key(_that.key);case PlanPick_New():
return new_();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  unset,TResult? Function( String key)?  key,TResult? Function()?  new_,}) {final _that = this;
switch (_that) {
case PlanPick_Unset() when unset != null:
return unset();case PlanPick_Key() when key != null:
return key(_that.key);case PlanPick_New() when new_ != null:
return new_();case _:
  return null;

}
}

}

/// @nodoc


class PlanPick_Unset extends PlanPick {
  const PlanPick_Unset(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanPick_Unset);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PlanPick.unset()';
}


}




/// @nodoc


class PlanPick_Key extends PlanPick {
  const PlanPick_Key({required this.key}): super._();
  

 final  String key;

/// Create a copy of PlanPick
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanPick_KeyCopyWith<PlanPick_Key> get copyWith => _$PlanPick_KeyCopyWithImpl<PlanPick_Key>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanPick_Key&&(identical(other.key, key) || other.key == key));
}


@override
int get hashCode => Object.hash(runtimeType,key);

@override
String toString() {
  return 'PlanPick.key(key: $key)';
}


}

/// @nodoc
abstract mixin class $PlanPick_KeyCopyWith<$Res> implements $PlanPickCopyWith<$Res> {
  factory $PlanPick_KeyCopyWith(PlanPick_Key value, $Res Function(PlanPick_Key) _then) = _$PlanPick_KeyCopyWithImpl;
@useResult
$Res call({
 String key
});




}
/// @nodoc
class _$PlanPick_KeyCopyWithImpl<$Res>
    implements $PlanPick_KeyCopyWith<$Res> {
  _$PlanPick_KeyCopyWithImpl(this._self, this._then);

  final PlanPick_Key _self;
  final $Res Function(PlanPick_Key) _then;

/// Create a copy of PlanPick
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,}) {
  return _then(PlanPick_Key(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PlanPick_New extends PlanPick {
  const PlanPick_New(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanPick_New);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PlanPick.new_()';
}


}




// dart format on
