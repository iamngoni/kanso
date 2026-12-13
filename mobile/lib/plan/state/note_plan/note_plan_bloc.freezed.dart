// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_plan_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotePlanEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePlanEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotePlanEvent()';
}


}

/// @nodoc
class $NotePlanEventCopyWith<$Res>  {
$NotePlanEventCopyWith(NotePlanEvent _, $Res Function(NotePlanEvent) __);
}


/// Adds pattern-matching-related methods to [NotePlanEvent].
extension NotePlanEventPatterns on NotePlanEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NotePlanStartedEvent value)?  started,TResult Function( NotePlanChangesReceivedEvent value)?  changesReceived,TResult Function( NotePlanBlockerAddedEvent value)?  blockerAdded,TResult Function( NotePlanBlockerRemovedEvent value)?  blockerRemoved,TResult Function( NotePlanFailureDismissedEvent value)?  failureDismissed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NotePlanStartedEvent() when started != null:
return started(_that);case NotePlanChangesReceivedEvent() when changesReceived != null:
return changesReceived(_that);case NotePlanBlockerAddedEvent() when blockerAdded != null:
return blockerAdded(_that);case NotePlanBlockerRemovedEvent() when blockerRemoved != null:
return blockerRemoved(_that);case NotePlanFailureDismissedEvent() when failureDismissed != null:
return failureDismissed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NotePlanStartedEvent value)  started,required TResult Function( NotePlanChangesReceivedEvent value)  changesReceived,required TResult Function( NotePlanBlockerAddedEvent value)  blockerAdded,required TResult Function( NotePlanBlockerRemovedEvent value)  blockerRemoved,required TResult Function( NotePlanFailureDismissedEvent value)  failureDismissed,}){
final _that = this;
switch (_that) {
case NotePlanStartedEvent():
return started(_that);case NotePlanChangesReceivedEvent():
return changesReceived(_that);case NotePlanBlockerAddedEvent():
return blockerAdded(_that);case NotePlanBlockerRemovedEvent():
return blockerRemoved(_that);case NotePlanFailureDismissedEvent():
return failureDismissed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NotePlanStartedEvent value)?  started,TResult? Function( NotePlanChangesReceivedEvent value)?  changesReceived,TResult? Function( NotePlanBlockerAddedEvent value)?  blockerAdded,TResult? Function( NotePlanBlockerRemovedEvent value)?  blockerRemoved,TResult? Function( NotePlanFailureDismissedEvent value)?  failureDismissed,}){
final _that = this;
switch (_that) {
case NotePlanStartedEvent() when started != null:
return started(_that);case NotePlanChangesReceivedEvent() when changesReceived != null:
return changesReceived(_that);case NotePlanBlockerAddedEvent() when blockerAdded != null:
return blockerAdded(_that);case NotePlanBlockerRemovedEvent() when blockerRemoved != null:
return blockerRemoved(_that);case NotePlanFailureDismissedEvent() when failureDismissed != null:
return failureDismissed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String noteId)?  started,TResult Function( List<String> ids)?  changesReceived,TResult Function( String blockerId)?  blockerAdded,TResult Function( String title)?  blockerRemoved,TResult Function()?  failureDismissed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NotePlanStartedEvent() when started != null:
return started(_that.noteId);case NotePlanChangesReceivedEvent() when changesReceived != null:
return changesReceived(_that.ids);case NotePlanBlockerAddedEvent() when blockerAdded != null:
return blockerAdded(_that.blockerId);case NotePlanBlockerRemovedEvent() when blockerRemoved != null:
return blockerRemoved(_that.title);case NotePlanFailureDismissedEvent() when failureDismissed != null:
return failureDismissed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String noteId)  started,required TResult Function( List<String> ids)  changesReceived,required TResult Function( String blockerId)  blockerAdded,required TResult Function( String title)  blockerRemoved,required TResult Function()  failureDismissed,}) {final _that = this;
switch (_that) {
case NotePlanStartedEvent():
return started(_that.noteId);case NotePlanChangesReceivedEvent():
return changesReceived(_that.ids);case NotePlanBlockerAddedEvent():
return blockerAdded(_that.blockerId);case NotePlanBlockerRemovedEvent():
return blockerRemoved(_that.title);case NotePlanFailureDismissedEvent():
return failureDismissed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String noteId)?  started,TResult? Function( List<String> ids)?  changesReceived,TResult? Function( String blockerId)?  blockerAdded,TResult? Function( String title)?  blockerRemoved,TResult? Function()?  failureDismissed,}) {final _that = this;
switch (_that) {
case NotePlanStartedEvent() when started != null:
return started(_that.noteId);case NotePlanChangesReceivedEvent() when changesReceived != null:
return changesReceived(_that.ids);case NotePlanBlockerAddedEvent() when blockerAdded != null:
return blockerAdded(_that.blockerId);case NotePlanBlockerRemovedEvent() when blockerRemoved != null:
return blockerRemoved(_that.title);case NotePlanFailureDismissedEvent() when failureDismissed != null:
return failureDismissed();case _:
  return null;

}
}

}

/// @nodoc


class NotePlanStartedEvent implements NotePlanEvent {
  const NotePlanStartedEvent(this.noteId);
  

 final  String noteId;

/// Create a copy of NotePlanEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotePlanStartedEventCopyWith<NotePlanStartedEvent> get copyWith => _$NotePlanStartedEventCopyWithImpl<NotePlanStartedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePlanStartedEvent&&(identical(other.noteId, noteId) || other.noteId == noteId));
}


@override
int get hashCode => Object.hash(runtimeType,noteId);

@override
String toString() {
  return 'NotePlanEvent.started(noteId: $noteId)';
}


}

/// @nodoc
abstract mixin class $NotePlanStartedEventCopyWith<$Res> implements $NotePlanEventCopyWith<$Res> {
  factory $NotePlanStartedEventCopyWith(NotePlanStartedEvent value, $Res Function(NotePlanStartedEvent) _then) = _$NotePlanStartedEventCopyWithImpl;
@useResult
$Res call({
 String noteId
});




}
/// @nodoc
class _$NotePlanStartedEventCopyWithImpl<$Res>
    implements $NotePlanStartedEventCopyWith<$Res> {
  _$NotePlanStartedEventCopyWithImpl(this._self, this._then);

  final NotePlanStartedEvent _self;
  final $Res Function(NotePlanStartedEvent) _then;

/// Create a copy of NotePlanEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? noteId = null,}) {
  return _then(NotePlanStartedEvent(
null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class NotePlanChangesReceivedEvent implements NotePlanEvent {
  const NotePlanChangesReceivedEvent(final  List<String> ids): _ids = ids;
  

 final  List<String> _ids;
 List<String> get ids {
  if (_ids is EqualUnmodifiableListView) return _ids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ids);
}


/// Create a copy of NotePlanEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotePlanChangesReceivedEventCopyWith<NotePlanChangesReceivedEvent> get copyWith => _$NotePlanChangesReceivedEventCopyWithImpl<NotePlanChangesReceivedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePlanChangesReceivedEvent&&const DeepCollectionEquality().equals(other._ids, _ids));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_ids));

@override
String toString() {
  return 'NotePlanEvent.changesReceived(ids: $ids)';
}


}

/// @nodoc
abstract mixin class $NotePlanChangesReceivedEventCopyWith<$Res> implements $NotePlanEventCopyWith<$Res> {
  factory $NotePlanChangesReceivedEventCopyWith(NotePlanChangesReceivedEvent value, $Res Function(NotePlanChangesReceivedEvent) _then) = _$NotePlanChangesReceivedEventCopyWithImpl;
@useResult
$Res call({
 List<String> ids
});




}
/// @nodoc
class _$NotePlanChangesReceivedEventCopyWithImpl<$Res>
    implements $NotePlanChangesReceivedEventCopyWith<$Res> {
  _$NotePlanChangesReceivedEventCopyWithImpl(this._self, this._then);

  final NotePlanChangesReceivedEvent _self;
  final $Res Function(NotePlanChangesReceivedEvent) _then;

/// Create a copy of NotePlanEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ids = null,}) {
  return _then(NotePlanChangesReceivedEvent(
null == ids ? _self._ids : ids // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc


class NotePlanBlockerAddedEvent implements NotePlanEvent {
  const NotePlanBlockerAddedEvent(this.blockerId);
  

 final  String blockerId;

/// Create a copy of NotePlanEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotePlanBlockerAddedEventCopyWith<NotePlanBlockerAddedEvent> get copyWith => _$NotePlanBlockerAddedEventCopyWithImpl<NotePlanBlockerAddedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePlanBlockerAddedEvent&&(identical(other.blockerId, blockerId) || other.blockerId == blockerId));
}


@override
int get hashCode => Object.hash(runtimeType,blockerId);

@override
String toString() {
  return 'NotePlanEvent.blockerAdded(blockerId: $blockerId)';
}


}

/// @nodoc
abstract mixin class $NotePlanBlockerAddedEventCopyWith<$Res> implements $NotePlanEventCopyWith<$Res> {
  factory $NotePlanBlockerAddedEventCopyWith(NotePlanBlockerAddedEvent value, $Res Function(NotePlanBlockerAddedEvent) _then) = _$NotePlanBlockerAddedEventCopyWithImpl;
@useResult
$Res call({
 String blockerId
});




}
/// @nodoc
class _$NotePlanBlockerAddedEventCopyWithImpl<$Res>
    implements $NotePlanBlockerAddedEventCopyWith<$Res> {
  _$NotePlanBlockerAddedEventCopyWithImpl(this._self, this._then);

  final NotePlanBlockerAddedEvent _self;
  final $Res Function(NotePlanBlockerAddedEvent) _then;

/// Create a copy of NotePlanEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? blockerId = null,}) {
  return _then(NotePlanBlockerAddedEvent(
null == blockerId ? _self.blockerId : blockerId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class NotePlanBlockerRemovedEvent implements NotePlanEvent {
  const NotePlanBlockerRemovedEvent(this.title);
  

 final  String title;

/// Create a copy of NotePlanEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotePlanBlockerRemovedEventCopyWith<NotePlanBlockerRemovedEvent> get copyWith => _$NotePlanBlockerRemovedEventCopyWithImpl<NotePlanBlockerRemovedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePlanBlockerRemovedEvent&&(identical(other.title, title) || other.title == title));
}


@override
int get hashCode => Object.hash(runtimeType,title);

@override
String toString() {
  return 'NotePlanEvent.blockerRemoved(title: $title)';
}


}

/// @nodoc
abstract mixin class $NotePlanBlockerRemovedEventCopyWith<$Res> implements $NotePlanEventCopyWith<$Res> {
  factory $NotePlanBlockerRemovedEventCopyWith(NotePlanBlockerRemovedEvent value, $Res Function(NotePlanBlockerRemovedEvent) _then) = _$NotePlanBlockerRemovedEventCopyWithImpl;
@useResult
$Res call({
 String title
});




}
/// @nodoc
class _$NotePlanBlockerRemovedEventCopyWithImpl<$Res>
    implements $NotePlanBlockerRemovedEventCopyWith<$Res> {
  _$NotePlanBlockerRemovedEventCopyWithImpl(this._self, this._then);

  final NotePlanBlockerRemovedEvent _self;
  final $Res Function(NotePlanBlockerRemovedEvent) _then;

/// Create a copy of NotePlanEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? title = null,}) {
  return _then(NotePlanBlockerRemovedEvent(
null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class NotePlanFailureDismissedEvent implements NotePlanEvent {
  const NotePlanFailureDismissedEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePlanFailureDismissedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotePlanEvent.failureDismissed()';
}


}




/// @nodoc
mixin _$NotePlanState {

/// The note the plan is of; null until started.
 String? get noteId;/// Whether the plan has been read once.
 bool get loaded;/// The plan; null while the note's notebook has none.
 NotePlan? get plan;/// Why the last change did not work, until it is dismissed.
 ApplicationError? get failure;
/// Create a copy of NotePlanState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotePlanStateCopyWith<NotePlanState> get copyWith => _$NotePlanStateCopyWithImpl<NotePlanState>(this as NotePlanState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePlanState&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.loaded, loaded) || other.loaded == loaded)&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,noteId,loaded,plan,failure);

@override
String toString() {
  return 'NotePlanState(noteId: $noteId, loaded: $loaded, plan: $plan, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $NotePlanStateCopyWith<$Res>  {
  factory $NotePlanStateCopyWith(NotePlanState value, $Res Function(NotePlanState) _then) = _$NotePlanStateCopyWithImpl;
@useResult
$Res call({
 String? noteId, bool loaded, NotePlan? plan, ApplicationError? failure
});


$ApplicationErrorCopyWith<$Res>? get failure;

}
/// @nodoc
class _$NotePlanStateCopyWithImpl<$Res>
    implements $NotePlanStateCopyWith<$Res> {
  _$NotePlanStateCopyWithImpl(this._self, this._then);

  final NotePlanState _self;
  final $Res Function(NotePlanState) _then;

/// Create a copy of NotePlanState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? noteId = freezed,Object? loaded = null,Object? plan = freezed,Object? failure = freezed,}) {
  return _then(_self.copyWith(
noteId: freezed == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String?,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as NotePlan?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ApplicationError?,
  ));
}
/// Create a copy of NotePlanState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApplicationErrorCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $ApplicationErrorCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotePlanState].
extension NotePlanStatePatterns on NotePlanState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotePlanState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotePlanState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotePlanState value)  $default,){
final _that = this;
switch (_that) {
case _NotePlanState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotePlanState value)?  $default,){
final _that = this;
switch (_that) {
case _NotePlanState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? noteId,  bool loaded,  NotePlan? plan,  ApplicationError? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotePlanState() when $default != null:
return $default(_that.noteId,_that.loaded,_that.plan,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? noteId,  bool loaded,  NotePlan? plan,  ApplicationError? failure)  $default,) {final _that = this;
switch (_that) {
case _NotePlanState():
return $default(_that.noteId,_that.loaded,_that.plan,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? noteId,  bool loaded,  NotePlan? plan,  ApplicationError? failure)?  $default,) {final _that = this;
switch (_that) {
case _NotePlanState() when $default != null:
return $default(_that.noteId,_that.loaded,_that.plan,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _NotePlanState implements NotePlanState {
  const _NotePlanState({this.noteId, this.loaded = false, this.plan, this.failure});
  

/// The note the plan is of; null until started.
@override final  String? noteId;
/// Whether the plan has been read once.
@override@JsonKey() final  bool loaded;
/// The plan; null while the note's notebook has none.
@override final  NotePlan? plan;
/// Why the last change did not work, until it is dismissed.
@override final  ApplicationError? failure;

/// Create a copy of NotePlanState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotePlanStateCopyWith<_NotePlanState> get copyWith => __$NotePlanStateCopyWithImpl<_NotePlanState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotePlanState&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.loaded, loaded) || other.loaded == loaded)&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,noteId,loaded,plan,failure);

@override
String toString() {
  return 'NotePlanState(noteId: $noteId, loaded: $loaded, plan: $plan, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$NotePlanStateCopyWith<$Res> implements $NotePlanStateCopyWith<$Res> {
  factory _$NotePlanStateCopyWith(_NotePlanState value, $Res Function(_NotePlanState) _then) = __$NotePlanStateCopyWithImpl;
@override @useResult
$Res call({
 String? noteId, bool loaded, NotePlan? plan, ApplicationError? failure
});


@override $ApplicationErrorCopyWith<$Res>? get failure;

}
/// @nodoc
class __$NotePlanStateCopyWithImpl<$Res>
    implements _$NotePlanStateCopyWith<$Res> {
  __$NotePlanStateCopyWithImpl(this._self, this._then);

  final _NotePlanState _self;
  final $Res Function(_NotePlanState) _then;

/// Create a copy of NotePlanState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? noteId = freezed,Object? loaded = null,Object? plan = freezed,Object? failure = freezed,}) {
  return _then(_NotePlanState(
noteId: freezed == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String?,loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as NotePlan?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ApplicationError?,
  ));
}

/// Create a copy of NotePlanState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApplicationErrorCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $ApplicationErrorCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
