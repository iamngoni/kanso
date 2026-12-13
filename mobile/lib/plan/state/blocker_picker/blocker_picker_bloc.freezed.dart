// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'blocker_picker_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BlockerPickerEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockerPickerEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BlockerPickerEvent()';
}


}

/// @nodoc
class $BlockerPickerEventCopyWith<$Res>  {
$BlockerPickerEventCopyWith(BlockerPickerEvent _, $Res Function(BlockerPickerEvent) __);
}


/// Adds pattern-matching-related methods to [BlockerPickerEvent].
extension BlockerPickerEventPatterns on BlockerPickerEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BlockerPickerStartedEvent value)?  started,TResult Function( BlockerPickerQueryChangedEvent value)?  queryChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BlockerPickerStartedEvent() when started != null:
return started(_that);case BlockerPickerQueryChangedEvent() when queryChanged != null:
return queryChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BlockerPickerStartedEvent value)  started,required TResult Function( BlockerPickerQueryChangedEvent value)  queryChanged,}){
final _that = this;
switch (_that) {
case BlockerPickerStartedEvent():
return started(_that);case BlockerPickerQueryChangedEvent():
return queryChanged(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BlockerPickerStartedEvent value)?  started,TResult? Function( BlockerPickerQueryChangedEvent value)?  queryChanged,}){
final _that = this;
switch (_that) {
case BlockerPickerStartedEvent() when started != null:
return started(_that);case BlockerPickerQueryChangedEvent() when queryChanged != null:
return queryChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String noteId)?  started,TResult Function( String query)?  queryChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BlockerPickerStartedEvent() when started != null:
return started(_that.noteId);case BlockerPickerQueryChangedEvent() when queryChanged != null:
return queryChanged(_that.query);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String noteId)  started,required TResult Function( String query)  queryChanged,}) {final _that = this;
switch (_that) {
case BlockerPickerStartedEvent():
return started(_that.noteId);case BlockerPickerQueryChangedEvent():
return queryChanged(_that.query);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String noteId)?  started,TResult? Function( String query)?  queryChanged,}) {final _that = this;
switch (_that) {
case BlockerPickerStartedEvent() when started != null:
return started(_that.noteId);case BlockerPickerQueryChangedEvent() when queryChanged != null:
return queryChanged(_that.query);case _:
  return null;

}
}

}

/// @nodoc


class BlockerPickerStartedEvent implements BlockerPickerEvent {
  const BlockerPickerStartedEvent(this.noteId);
  

 final  String noteId;

/// Create a copy of BlockerPickerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockerPickerStartedEventCopyWith<BlockerPickerStartedEvent> get copyWith => _$BlockerPickerStartedEventCopyWithImpl<BlockerPickerStartedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockerPickerStartedEvent&&(identical(other.noteId, noteId) || other.noteId == noteId));
}


@override
int get hashCode => Object.hash(runtimeType,noteId);

@override
String toString() {
  return 'BlockerPickerEvent.started(noteId: $noteId)';
}


}

/// @nodoc
abstract mixin class $BlockerPickerStartedEventCopyWith<$Res> implements $BlockerPickerEventCopyWith<$Res> {
  factory $BlockerPickerStartedEventCopyWith(BlockerPickerStartedEvent value, $Res Function(BlockerPickerStartedEvent) _then) = _$BlockerPickerStartedEventCopyWithImpl;
@useResult
$Res call({
 String noteId
});




}
/// @nodoc
class _$BlockerPickerStartedEventCopyWithImpl<$Res>
    implements $BlockerPickerStartedEventCopyWith<$Res> {
  _$BlockerPickerStartedEventCopyWithImpl(this._self, this._then);

  final BlockerPickerStartedEvent _self;
  final $Res Function(BlockerPickerStartedEvent) _then;

/// Create a copy of BlockerPickerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? noteId = null,}) {
  return _then(BlockerPickerStartedEvent(
null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class BlockerPickerQueryChangedEvent implements BlockerPickerEvent {
  const BlockerPickerQueryChangedEvent(this.query);
  

 final  String query;

/// Create a copy of BlockerPickerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockerPickerQueryChangedEventCopyWith<BlockerPickerQueryChangedEvent> get copyWith => _$BlockerPickerQueryChangedEventCopyWithImpl<BlockerPickerQueryChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockerPickerQueryChangedEvent&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode => Object.hash(runtimeType,query);

@override
String toString() {
  return 'BlockerPickerEvent.queryChanged(query: $query)';
}


}

/// @nodoc
abstract mixin class $BlockerPickerQueryChangedEventCopyWith<$Res> implements $BlockerPickerEventCopyWith<$Res> {
  factory $BlockerPickerQueryChangedEventCopyWith(BlockerPickerQueryChangedEvent value, $Res Function(BlockerPickerQueryChangedEvent) _then) = _$BlockerPickerQueryChangedEventCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class _$BlockerPickerQueryChangedEventCopyWithImpl<$Res>
    implements $BlockerPickerQueryChangedEventCopyWith<$Res> {
  _$BlockerPickerQueryChangedEventCopyWithImpl(this._self, this._then);

  final BlockerPickerQueryChangedEvent _self;
  final $Res Function(BlockerPickerQueryChangedEvent) _then;

/// Create a copy of BlockerPickerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(BlockerPickerQueryChangedEvent(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$BlockerPickerState {

/// The note whose blocked-by is being picked; null until started.
 String? get noteId;/// What was typed.
 String get query;/// Whether the notes have been read once.
 bool get loaded;/// The notes with the typed words in their title.
 List<PlanNoteChoice> get choices;
/// Create a copy of BlockerPickerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockerPickerStateCopyWith<BlockerPickerState> get copyWith => _$BlockerPickerStateCopyWithImpl<BlockerPickerState>(this as BlockerPickerState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockerPickerState&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.query, query) || other.query == query)&&(identical(other.loaded, loaded) || other.loaded == loaded)&&const DeepCollectionEquality().equals(other.choices, choices));
}


@override
int get hashCode => Object.hash(runtimeType,noteId,query,loaded,const DeepCollectionEquality().hash(choices));

@override
String toString() {
  return 'BlockerPickerState(noteId: $noteId, query: $query, loaded: $loaded, choices: $choices)';
}


}

/// @nodoc
abstract mixin class $BlockerPickerStateCopyWith<$Res>  {
  factory $BlockerPickerStateCopyWith(BlockerPickerState value, $Res Function(BlockerPickerState) _then) = _$BlockerPickerStateCopyWithImpl;
@useResult
$Res call({
 String? noteId, String query, bool loaded, List<PlanNoteChoice> choices
});




}
/// @nodoc
class _$BlockerPickerStateCopyWithImpl<$Res>
    implements $BlockerPickerStateCopyWith<$Res> {
  _$BlockerPickerStateCopyWithImpl(this._self, this._then);

  final BlockerPickerState _self;
  final $Res Function(BlockerPickerState) _then;

/// Create a copy of BlockerPickerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? noteId = freezed,Object? query = null,Object? loaded = null,Object? choices = null,}) {
  return _then(_self.copyWith(
noteId: freezed == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,choices: null == choices ? _self.choices : choices // ignore: cast_nullable_to_non_nullable
as List<PlanNoteChoice>,
  ));
}

}


/// Adds pattern-matching-related methods to [BlockerPickerState].
extension BlockerPickerStatePatterns on BlockerPickerState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BlockerPickerState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BlockerPickerState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BlockerPickerState value)  $default,){
final _that = this;
switch (_that) {
case _BlockerPickerState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BlockerPickerState value)?  $default,){
final _that = this;
switch (_that) {
case _BlockerPickerState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? noteId,  String query,  bool loaded,  List<PlanNoteChoice> choices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BlockerPickerState() when $default != null:
return $default(_that.noteId,_that.query,_that.loaded,_that.choices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? noteId,  String query,  bool loaded,  List<PlanNoteChoice> choices)  $default,) {final _that = this;
switch (_that) {
case _BlockerPickerState():
return $default(_that.noteId,_that.query,_that.loaded,_that.choices);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? noteId,  String query,  bool loaded,  List<PlanNoteChoice> choices)?  $default,) {final _that = this;
switch (_that) {
case _BlockerPickerState() when $default != null:
return $default(_that.noteId,_that.query,_that.loaded,_that.choices);case _:
  return null;

}
}

}

/// @nodoc


class _BlockerPickerState implements BlockerPickerState {
  const _BlockerPickerState({this.noteId, this.query = '', this.loaded = false, final  List<PlanNoteChoice> choices = const <PlanNoteChoice>[]}): _choices = choices;
  

/// The note whose blocked-by is being picked; null until started.
@override final  String? noteId;
/// What was typed.
@override@JsonKey() final  String query;
/// Whether the notes have been read once.
@override@JsonKey() final  bool loaded;
/// The notes with the typed words in their title.
 final  List<PlanNoteChoice> _choices;
/// The notes with the typed words in their title.
@override@JsonKey() List<PlanNoteChoice> get choices {
  if (_choices is EqualUnmodifiableListView) return _choices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_choices);
}


/// Create a copy of BlockerPickerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BlockerPickerStateCopyWith<_BlockerPickerState> get copyWith => __$BlockerPickerStateCopyWithImpl<_BlockerPickerState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BlockerPickerState&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.query, query) || other.query == query)&&(identical(other.loaded, loaded) || other.loaded == loaded)&&const DeepCollectionEquality().equals(other._choices, _choices));
}


@override
int get hashCode => Object.hash(runtimeType,noteId,query,loaded,const DeepCollectionEquality().hash(_choices));

@override
String toString() {
  return 'BlockerPickerState(noteId: $noteId, query: $query, loaded: $loaded, choices: $choices)';
}


}

/// @nodoc
abstract mixin class _$BlockerPickerStateCopyWith<$Res> implements $BlockerPickerStateCopyWith<$Res> {
  factory _$BlockerPickerStateCopyWith(_BlockerPickerState value, $Res Function(_BlockerPickerState) _then) = __$BlockerPickerStateCopyWithImpl;
@override @useResult
$Res call({
 String? noteId, String query, bool loaded, List<PlanNoteChoice> choices
});




}
/// @nodoc
class __$BlockerPickerStateCopyWithImpl<$Res>
    implements _$BlockerPickerStateCopyWith<$Res> {
  __$BlockerPickerStateCopyWithImpl(this._self, this._then);

  final _BlockerPickerState _self;
  final $Res Function(_BlockerPickerState) _then;

/// Create a copy of BlockerPickerState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? noteId = freezed,Object? query = null,Object? loaded = null,Object? choices = null,}) {
  return _then(_BlockerPickerState(
noteId: freezed == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,choices: null == choices ? _self._choices : choices // ignore: cast_nullable_to_non_nullable
as List<PlanNoteChoice>,
  ));
}


}

// dart format on
