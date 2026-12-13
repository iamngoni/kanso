// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'timeline_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TimelineEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TimelineEvent()';
}


}

/// @nodoc
class $TimelineEventCopyWith<$Res>  {
$TimelineEventCopyWith(TimelineEvent _, $Res Function(TimelineEvent) __);
}


/// Adds pattern-matching-related methods to [TimelineEvent].
extension TimelineEventPatterns on TimelineEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TimelineStartedEvent value)?  started,TResult Function( TimelineViewportChangedEvent value)?  viewportChanged,TResult Function( TimelineZoomChangedEvent value)?  zoomChanged,TResult Function( TimelineGroupChangedEvent value)?  groupChanged,TResult Function( TimelineChildrenToggledEvent value)?  childrenToggled,TResult Function( TimelineFoldToggledEvent value)?  foldToggled,TResult Function( TimelineTodayPressedEvent value)?  todayPressed,TResult Function( TimelineChangesReceivedEvent value)?  changesReceived,TResult Function( TimelineRetriedEvent value)?  retried,TResult Function( TimelineSelectedEvent value)?  selected,TResult Function( TimelineDatesChangedEvent value)?  datesChanged,TResult Function( TimelineDoneMarkedEvent value)?  doneMarked,TResult Function( TimelineNoticeDismissedEvent value)?  noticeDismissed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TimelineStartedEvent() when started != null:
return started(_that);case TimelineViewportChangedEvent() when viewportChanged != null:
return viewportChanged(_that);case TimelineZoomChangedEvent() when zoomChanged != null:
return zoomChanged(_that);case TimelineGroupChangedEvent() when groupChanged != null:
return groupChanged(_that);case TimelineChildrenToggledEvent() when childrenToggled != null:
return childrenToggled(_that);case TimelineFoldToggledEvent() when foldToggled != null:
return foldToggled(_that);case TimelineTodayPressedEvent() when todayPressed != null:
return todayPressed(_that);case TimelineChangesReceivedEvent() when changesReceived != null:
return changesReceived(_that);case TimelineRetriedEvent() when retried != null:
return retried(_that);case TimelineSelectedEvent() when selected != null:
return selected(_that);case TimelineDatesChangedEvent() when datesChanged != null:
return datesChanged(_that);case TimelineDoneMarkedEvent() when doneMarked != null:
return doneMarked(_that);case TimelineNoticeDismissedEvent() when noticeDismissed != null:
return noticeDismissed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TimelineStartedEvent value)  started,required TResult Function( TimelineViewportChangedEvent value)  viewportChanged,required TResult Function( TimelineZoomChangedEvent value)  zoomChanged,required TResult Function( TimelineGroupChangedEvent value)  groupChanged,required TResult Function( TimelineChildrenToggledEvent value)  childrenToggled,required TResult Function( TimelineFoldToggledEvent value)  foldToggled,required TResult Function( TimelineTodayPressedEvent value)  todayPressed,required TResult Function( TimelineChangesReceivedEvent value)  changesReceived,required TResult Function( TimelineRetriedEvent value)  retried,required TResult Function( TimelineSelectedEvent value)  selected,required TResult Function( TimelineDatesChangedEvent value)  datesChanged,required TResult Function( TimelineDoneMarkedEvent value)  doneMarked,required TResult Function( TimelineNoticeDismissedEvent value)  noticeDismissed,}){
final _that = this;
switch (_that) {
case TimelineStartedEvent():
return started(_that);case TimelineViewportChangedEvent():
return viewportChanged(_that);case TimelineZoomChangedEvent():
return zoomChanged(_that);case TimelineGroupChangedEvent():
return groupChanged(_that);case TimelineChildrenToggledEvent():
return childrenToggled(_that);case TimelineFoldToggledEvent():
return foldToggled(_that);case TimelineTodayPressedEvent():
return todayPressed(_that);case TimelineChangesReceivedEvent():
return changesReceived(_that);case TimelineRetriedEvent():
return retried(_that);case TimelineSelectedEvent():
return selected(_that);case TimelineDatesChangedEvent():
return datesChanged(_that);case TimelineDoneMarkedEvent():
return doneMarked(_that);case TimelineNoticeDismissedEvent():
return noticeDismissed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TimelineStartedEvent value)?  started,TResult? Function( TimelineViewportChangedEvent value)?  viewportChanged,TResult? Function( TimelineZoomChangedEvent value)?  zoomChanged,TResult? Function( TimelineGroupChangedEvent value)?  groupChanged,TResult? Function( TimelineChildrenToggledEvent value)?  childrenToggled,TResult? Function( TimelineFoldToggledEvent value)?  foldToggled,TResult? Function( TimelineTodayPressedEvent value)?  todayPressed,TResult? Function( TimelineChangesReceivedEvent value)?  changesReceived,TResult? Function( TimelineRetriedEvent value)?  retried,TResult? Function( TimelineSelectedEvent value)?  selected,TResult? Function( TimelineDatesChangedEvent value)?  datesChanged,TResult? Function( TimelineDoneMarkedEvent value)?  doneMarked,TResult? Function( TimelineNoticeDismissedEvent value)?  noticeDismissed,}){
final _that = this;
switch (_that) {
case TimelineStartedEvent() when started != null:
return started(_that);case TimelineViewportChangedEvent() when viewportChanged != null:
return viewportChanged(_that);case TimelineZoomChangedEvent() when zoomChanged != null:
return zoomChanged(_that);case TimelineGroupChangedEvent() when groupChanged != null:
return groupChanged(_that);case TimelineChildrenToggledEvent() when childrenToggled != null:
return childrenToggled(_that);case TimelineFoldToggledEvent() when foldToggled != null:
return foldToggled(_that);case TimelineTodayPressedEvent() when todayPressed != null:
return todayPressed(_that);case TimelineChangesReceivedEvent() when changesReceived != null:
return changesReceived(_that);case TimelineRetriedEvent() when retried != null:
return retried(_that);case TimelineSelectedEvent() when selected != null:
return selected(_that);case TimelineDatesChangedEvent() when datesChanged != null:
return datesChanged(_that);case TimelineDoneMarkedEvent() when doneMarked != null:
return doneMarked(_that);case TimelineNoticeDismissedEvent() when noticeDismissed != null:
return noticeDismissed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String bookId,  int today,  int minDays)?  started,TResult Function( int minDays)?  viewportChanged,TResult Function( TimelineZoom zoom,  int? focusDay)?  zoomChanged,TResult Function( TimelineGroup group)?  groupChanged,TResult Function( bool include)?  childrenToggled,TResult Function( String key)?  foldToggled,TResult Function()?  todayPressed,TResult Function( List<String> ids)?  changesReceived,TResult Function()?  retried,TResult Function( String? noteId)?  selected,TResult Function( String noteId,  TimelineEdit edit)?  datesChanged,TResult Function( String noteId)?  doneMarked,TResult Function()?  noticeDismissed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TimelineStartedEvent() when started != null:
return started(_that.bookId,_that.today,_that.minDays);case TimelineViewportChangedEvent() when viewportChanged != null:
return viewportChanged(_that.minDays);case TimelineZoomChangedEvent() when zoomChanged != null:
return zoomChanged(_that.zoom,_that.focusDay);case TimelineGroupChangedEvent() when groupChanged != null:
return groupChanged(_that.group);case TimelineChildrenToggledEvent() when childrenToggled != null:
return childrenToggled(_that.include);case TimelineFoldToggledEvent() when foldToggled != null:
return foldToggled(_that.key);case TimelineTodayPressedEvent() when todayPressed != null:
return todayPressed();case TimelineChangesReceivedEvent() when changesReceived != null:
return changesReceived(_that.ids);case TimelineRetriedEvent() when retried != null:
return retried();case TimelineSelectedEvent() when selected != null:
return selected(_that.noteId);case TimelineDatesChangedEvent() when datesChanged != null:
return datesChanged(_that.noteId,_that.edit);case TimelineDoneMarkedEvent() when doneMarked != null:
return doneMarked(_that.noteId);case TimelineNoticeDismissedEvent() when noticeDismissed != null:
return noticeDismissed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String bookId,  int today,  int minDays)  started,required TResult Function( int minDays)  viewportChanged,required TResult Function( TimelineZoom zoom,  int? focusDay)  zoomChanged,required TResult Function( TimelineGroup group)  groupChanged,required TResult Function( bool include)  childrenToggled,required TResult Function( String key)  foldToggled,required TResult Function()  todayPressed,required TResult Function( List<String> ids)  changesReceived,required TResult Function()  retried,required TResult Function( String? noteId)  selected,required TResult Function( String noteId,  TimelineEdit edit)  datesChanged,required TResult Function( String noteId)  doneMarked,required TResult Function()  noticeDismissed,}) {final _that = this;
switch (_that) {
case TimelineStartedEvent():
return started(_that.bookId,_that.today,_that.minDays);case TimelineViewportChangedEvent():
return viewportChanged(_that.minDays);case TimelineZoomChangedEvent():
return zoomChanged(_that.zoom,_that.focusDay);case TimelineGroupChangedEvent():
return groupChanged(_that.group);case TimelineChildrenToggledEvent():
return childrenToggled(_that.include);case TimelineFoldToggledEvent():
return foldToggled(_that.key);case TimelineTodayPressedEvent():
return todayPressed();case TimelineChangesReceivedEvent():
return changesReceived(_that.ids);case TimelineRetriedEvent():
return retried();case TimelineSelectedEvent():
return selected(_that.noteId);case TimelineDatesChangedEvent():
return datesChanged(_that.noteId,_that.edit);case TimelineDoneMarkedEvent():
return doneMarked(_that.noteId);case TimelineNoticeDismissedEvent():
return noticeDismissed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String bookId,  int today,  int minDays)?  started,TResult? Function( int minDays)?  viewportChanged,TResult? Function( TimelineZoom zoom,  int? focusDay)?  zoomChanged,TResult? Function( TimelineGroup group)?  groupChanged,TResult? Function( bool include)?  childrenToggled,TResult? Function( String key)?  foldToggled,TResult? Function()?  todayPressed,TResult? Function( List<String> ids)?  changesReceived,TResult? Function()?  retried,TResult? Function( String? noteId)?  selected,TResult? Function( String noteId,  TimelineEdit edit)?  datesChanged,TResult? Function( String noteId)?  doneMarked,TResult? Function()?  noticeDismissed,}) {final _that = this;
switch (_that) {
case TimelineStartedEvent() when started != null:
return started(_that.bookId,_that.today,_that.minDays);case TimelineViewportChangedEvent() when viewportChanged != null:
return viewportChanged(_that.minDays);case TimelineZoomChangedEvent() when zoomChanged != null:
return zoomChanged(_that.zoom,_that.focusDay);case TimelineGroupChangedEvent() when groupChanged != null:
return groupChanged(_that.group);case TimelineChildrenToggledEvent() when childrenToggled != null:
return childrenToggled(_that.include);case TimelineFoldToggledEvent() when foldToggled != null:
return foldToggled(_that.key);case TimelineTodayPressedEvent() when todayPressed != null:
return todayPressed();case TimelineChangesReceivedEvent() when changesReceived != null:
return changesReceived(_that.ids);case TimelineRetriedEvent() when retried != null:
return retried();case TimelineSelectedEvent() when selected != null:
return selected(_that.noteId);case TimelineDatesChangedEvent() when datesChanged != null:
return datesChanged(_that.noteId,_that.edit);case TimelineDoneMarkedEvent() when doneMarked != null:
return doneMarked(_that.noteId);case TimelineNoticeDismissedEvent() when noticeDismissed != null:
return noticeDismissed();case _:
  return null;

}
}

}

/// @nodoc


class TimelineStartedEvent implements TimelineEvent {
  const TimelineStartedEvent({required this.bookId, required this.today, required this.minDays});
  

 final  String bookId;
 final  int today;
 final  int minDays;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineStartedEventCopyWith<TimelineStartedEvent> get copyWith => _$TimelineStartedEventCopyWithImpl<TimelineStartedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineStartedEvent&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.today, today) || other.today == today)&&(identical(other.minDays, minDays) || other.minDays == minDays));
}


@override
int get hashCode => Object.hash(runtimeType,bookId,today,minDays);

@override
String toString() {
  return 'TimelineEvent.started(bookId: $bookId, today: $today, minDays: $minDays)';
}


}

/// @nodoc
abstract mixin class $TimelineStartedEventCopyWith<$Res> implements $TimelineEventCopyWith<$Res> {
  factory $TimelineStartedEventCopyWith(TimelineStartedEvent value, $Res Function(TimelineStartedEvent) _then) = _$TimelineStartedEventCopyWithImpl;
@useResult
$Res call({
 String bookId, int today, int minDays
});




}
/// @nodoc
class _$TimelineStartedEventCopyWithImpl<$Res>
    implements $TimelineStartedEventCopyWith<$Res> {
  _$TimelineStartedEventCopyWithImpl(this._self, this._then);

  final TimelineStartedEvent _self;
  final $Res Function(TimelineStartedEvent) _then;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? today = null,Object? minDays = null,}) {
  return _then(TimelineStartedEvent(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as int,minDays: null == minDays ? _self.minDays : minDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class TimelineViewportChangedEvent implements TimelineEvent {
  const TimelineViewportChangedEvent(this.minDays);
  

 final  int minDays;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineViewportChangedEventCopyWith<TimelineViewportChangedEvent> get copyWith => _$TimelineViewportChangedEventCopyWithImpl<TimelineViewportChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineViewportChangedEvent&&(identical(other.minDays, minDays) || other.minDays == minDays));
}


@override
int get hashCode => Object.hash(runtimeType,minDays);

@override
String toString() {
  return 'TimelineEvent.viewportChanged(minDays: $minDays)';
}


}

/// @nodoc
abstract mixin class $TimelineViewportChangedEventCopyWith<$Res> implements $TimelineEventCopyWith<$Res> {
  factory $TimelineViewportChangedEventCopyWith(TimelineViewportChangedEvent value, $Res Function(TimelineViewportChangedEvent) _then) = _$TimelineViewportChangedEventCopyWithImpl;
@useResult
$Res call({
 int minDays
});




}
/// @nodoc
class _$TimelineViewportChangedEventCopyWithImpl<$Res>
    implements $TimelineViewportChangedEventCopyWith<$Res> {
  _$TimelineViewportChangedEventCopyWithImpl(this._self, this._then);

  final TimelineViewportChangedEvent _self;
  final $Res Function(TimelineViewportChangedEvent) _then;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? minDays = null,}) {
  return _then(TimelineViewportChangedEvent(
null == minDays ? _self.minDays : minDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class TimelineZoomChangedEvent implements TimelineEvent {
  const TimelineZoomChangedEvent(this.zoom, {this.focusDay});
  

 final  TimelineZoom zoom;
 final  int? focusDay;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineZoomChangedEventCopyWith<TimelineZoomChangedEvent> get copyWith => _$TimelineZoomChangedEventCopyWithImpl<TimelineZoomChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineZoomChangedEvent&&(identical(other.zoom, zoom) || other.zoom == zoom)&&(identical(other.focusDay, focusDay) || other.focusDay == focusDay));
}


@override
int get hashCode => Object.hash(runtimeType,zoom,focusDay);

@override
String toString() {
  return 'TimelineEvent.zoomChanged(zoom: $zoom, focusDay: $focusDay)';
}


}

/// @nodoc
abstract mixin class $TimelineZoomChangedEventCopyWith<$Res> implements $TimelineEventCopyWith<$Res> {
  factory $TimelineZoomChangedEventCopyWith(TimelineZoomChangedEvent value, $Res Function(TimelineZoomChangedEvent) _then) = _$TimelineZoomChangedEventCopyWithImpl;
@useResult
$Res call({
 TimelineZoom zoom, int? focusDay
});




}
/// @nodoc
class _$TimelineZoomChangedEventCopyWithImpl<$Res>
    implements $TimelineZoomChangedEventCopyWith<$Res> {
  _$TimelineZoomChangedEventCopyWithImpl(this._self, this._then);

  final TimelineZoomChangedEvent _self;
  final $Res Function(TimelineZoomChangedEvent) _then;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? zoom = null,Object? focusDay = freezed,}) {
  return _then(TimelineZoomChangedEvent(
null == zoom ? _self.zoom : zoom // ignore: cast_nullable_to_non_nullable
as TimelineZoom,focusDay: freezed == focusDay ? _self.focusDay : focusDay // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class TimelineGroupChangedEvent implements TimelineEvent {
  const TimelineGroupChangedEvent(this.group);
  

 final  TimelineGroup group;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineGroupChangedEventCopyWith<TimelineGroupChangedEvent> get copyWith => _$TimelineGroupChangedEventCopyWithImpl<TimelineGroupChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineGroupChangedEvent&&(identical(other.group, group) || other.group == group));
}


@override
int get hashCode => Object.hash(runtimeType,group);

@override
String toString() {
  return 'TimelineEvent.groupChanged(group: $group)';
}


}

/// @nodoc
abstract mixin class $TimelineGroupChangedEventCopyWith<$Res> implements $TimelineEventCopyWith<$Res> {
  factory $TimelineGroupChangedEventCopyWith(TimelineGroupChangedEvent value, $Res Function(TimelineGroupChangedEvent) _then) = _$TimelineGroupChangedEventCopyWithImpl;
@useResult
$Res call({
 TimelineGroup group
});


$TimelineGroupCopyWith<$Res> get group;

}
/// @nodoc
class _$TimelineGroupChangedEventCopyWithImpl<$Res>
    implements $TimelineGroupChangedEventCopyWith<$Res> {
  _$TimelineGroupChangedEventCopyWithImpl(this._self, this._then);

  final TimelineGroupChangedEvent _self;
  final $Res Function(TimelineGroupChangedEvent) _then;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? group = null,}) {
  return _then(TimelineGroupChangedEvent(
null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as TimelineGroup,
  ));
}

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimelineGroupCopyWith<$Res> get group {
  
  return $TimelineGroupCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}
}

/// @nodoc


class TimelineChildrenToggledEvent implements TimelineEvent {
  const TimelineChildrenToggledEvent({required this.include});
  

 final  bool include;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineChildrenToggledEventCopyWith<TimelineChildrenToggledEvent> get copyWith => _$TimelineChildrenToggledEventCopyWithImpl<TimelineChildrenToggledEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineChildrenToggledEvent&&(identical(other.include, include) || other.include == include));
}


@override
int get hashCode => Object.hash(runtimeType,include);

@override
String toString() {
  return 'TimelineEvent.childrenToggled(include: $include)';
}


}

/// @nodoc
abstract mixin class $TimelineChildrenToggledEventCopyWith<$Res> implements $TimelineEventCopyWith<$Res> {
  factory $TimelineChildrenToggledEventCopyWith(TimelineChildrenToggledEvent value, $Res Function(TimelineChildrenToggledEvent) _then) = _$TimelineChildrenToggledEventCopyWithImpl;
@useResult
$Res call({
 bool include
});




}
/// @nodoc
class _$TimelineChildrenToggledEventCopyWithImpl<$Res>
    implements $TimelineChildrenToggledEventCopyWith<$Res> {
  _$TimelineChildrenToggledEventCopyWithImpl(this._self, this._then);

  final TimelineChildrenToggledEvent _self;
  final $Res Function(TimelineChildrenToggledEvent) _then;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? include = null,}) {
  return _then(TimelineChildrenToggledEvent(
include: null == include ? _self.include : include // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class TimelineFoldToggledEvent implements TimelineEvent {
  const TimelineFoldToggledEvent(this.key);
  

 final  String key;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineFoldToggledEventCopyWith<TimelineFoldToggledEvent> get copyWith => _$TimelineFoldToggledEventCopyWithImpl<TimelineFoldToggledEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineFoldToggledEvent&&(identical(other.key, key) || other.key == key));
}


@override
int get hashCode => Object.hash(runtimeType,key);

@override
String toString() {
  return 'TimelineEvent.foldToggled(key: $key)';
}


}

/// @nodoc
abstract mixin class $TimelineFoldToggledEventCopyWith<$Res> implements $TimelineEventCopyWith<$Res> {
  factory $TimelineFoldToggledEventCopyWith(TimelineFoldToggledEvent value, $Res Function(TimelineFoldToggledEvent) _then) = _$TimelineFoldToggledEventCopyWithImpl;
@useResult
$Res call({
 String key
});




}
/// @nodoc
class _$TimelineFoldToggledEventCopyWithImpl<$Res>
    implements $TimelineFoldToggledEventCopyWith<$Res> {
  _$TimelineFoldToggledEventCopyWithImpl(this._self, this._then);

  final TimelineFoldToggledEvent _self;
  final $Res Function(TimelineFoldToggledEvent) _then;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,}) {
  return _then(TimelineFoldToggledEvent(
null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class TimelineTodayPressedEvent implements TimelineEvent {
  const TimelineTodayPressedEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineTodayPressedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TimelineEvent.todayPressed()';
}


}




/// @nodoc


class TimelineChangesReceivedEvent implements TimelineEvent {
  const TimelineChangesReceivedEvent(final  List<String> ids): _ids = ids;
  

 final  List<String> _ids;
 List<String> get ids {
  if (_ids is EqualUnmodifiableListView) return _ids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ids);
}


/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineChangesReceivedEventCopyWith<TimelineChangesReceivedEvent> get copyWith => _$TimelineChangesReceivedEventCopyWithImpl<TimelineChangesReceivedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineChangesReceivedEvent&&const DeepCollectionEquality().equals(other._ids, _ids));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_ids));

@override
String toString() {
  return 'TimelineEvent.changesReceived(ids: $ids)';
}


}

/// @nodoc
abstract mixin class $TimelineChangesReceivedEventCopyWith<$Res> implements $TimelineEventCopyWith<$Res> {
  factory $TimelineChangesReceivedEventCopyWith(TimelineChangesReceivedEvent value, $Res Function(TimelineChangesReceivedEvent) _then) = _$TimelineChangesReceivedEventCopyWithImpl;
@useResult
$Res call({
 List<String> ids
});




}
/// @nodoc
class _$TimelineChangesReceivedEventCopyWithImpl<$Res>
    implements $TimelineChangesReceivedEventCopyWith<$Res> {
  _$TimelineChangesReceivedEventCopyWithImpl(this._self, this._then);

  final TimelineChangesReceivedEvent _self;
  final $Res Function(TimelineChangesReceivedEvent) _then;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ids = null,}) {
  return _then(TimelineChangesReceivedEvent(
null == ids ? _self._ids : ids // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc


class TimelineRetriedEvent implements TimelineEvent {
  const TimelineRetriedEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineRetriedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TimelineEvent.retried()';
}


}




/// @nodoc


class TimelineSelectedEvent implements TimelineEvent {
  const TimelineSelectedEvent(this.noteId);
  

 final  String? noteId;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineSelectedEventCopyWith<TimelineSelectedEvent> get copyWith => _$TimelineSelectedEventCopyWithImpl<TimelineSelectedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineSelectedEvent&&(identical(other.noteId, noteId) || other.noteId == noteId));
}


@override
int get hashCode => Object.hash(runtimeType,noteId);

@override
String toString() {
  return 'TimelineEvent.selected(noteId: $noteId)';
}


}

/// @nodoc
abstract mixin class $TimelineSelectedEventCopyWith<$Res> implements $TimelineEventCopyWith<$Res> {
  factory $TimelineSelectedEventCopyWith(TimelineSelectedEvent value, $Res Function(TimelineSelectedEvent) _then) = _$TimelineSelectedEventCopyWithImpl;
@useResult
$Res call({
 String? noteId
});




}
/// @nodoc
class _$TimelineSelectedEventCopyWithImpl<$Res>
    implements $TimelineSelectedEventCopyWith<$Res> {
  _$TimelineSelectedEventCopyWithImpl(this._self, this._then);

  final TimelineSelectedEvent _self;
  final $Res Function(TimelineSelectedEvent) _then;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? noteId = freezed,}) {
  return _then(TimelineSelectedEvent(
freezed == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class TimelineDatesChangedEvent implements TimelineEvent {
  const TimelineDatesChangedEvent({required this.noteId, required this.edit});
  

 final  String noteId;
 final  TimelineEdit edit;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineDatesChangedEventCopyWith<TimelineDatesChangedEvent> get copyWith => _$TimelineDatesChangedEventCopyWithImpl<TimelineDatesChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineDatesChangedEvent&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.edit, edit) || other.edit == edit));
}


@override
int get hashCode => Object.hash(runtimeType,noteId,edit);

@override
String toString() {
  return 'TimelineEvent.datesChanged(noteId: $noteId, edit: $edit)';
}


}

/// @nodoc
abstract mixin class $TimelineDatesChangedEventCopyWith<$Res> implements $TimelineEventCopyWith<$Res> {
  factory $TimelineDatesChangedEventCopyWith(TimelineDatesChangedEvent value, $Res Function(TimelineDatesChangedEvent) _then) = _$TimelineDatesChangedEventCopyWithImpl;
@useResult
$Res call({
 String noteId, TimelineEdit edit
});


$TimelineEditCopyWith<$Res> get edit;

}
/// @nodoc
class _$TimelineDatesChangedEventCopyWithImpl<$Res>
    implements $TimelineDatesChangedEventCopyWith<$Res> {
  _$TimelineDatesChangedEventCopyWithImpl(this._self, this._then);

  final TimelineDatesChangedEvent _self;
  final $Res Function(TimelineDatesChangedEvent) _then;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? noteId = null,Object? edit = null,}) {
  return _then(TimelineDatesChangedEvent(
noteId: null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,edit: null == edit ? _self.edit : edit // ignore: cast_nullable_to_non_nullable
as TimelineEdit,
  ));
}

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimelineEditCopyWith<$Res> get edit {
  
  return $TimelineEditCopyWith<$Res>(_self.edit, (value) {
    return _then(_self.copyWith(edit: value));
  });
}
}

/// @nodoc


class TimelineDoneMarkedEvent implements TimelineEvent {
  const TimelineDoneMarkedEvent(this.noteId);
  

 final  String noteId;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineDoneMarkedEventCopyWith<TimelineDoneMarkedEvent> get copyWith => _$TimelineDoneMarkedEventCopyWithImpl<TimelineDoneMarkedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineDoneMarkedEvent&&(identical(other.noteId, noteId) || other.noteId == noteId));
}


@override
int get hashCode => Object.hash(runtimeType,noteId);

@override
String toString() {
  return 'TimelineEvent.doneMarked(noteId: $noteId)';
}


}

/// @nodoc
abstract mixin class $TimelineDoneMarkedEventCopyWith<$Res> implements $TimelineEventCopyWith<$Res> {
  factory $TimelineDoneMarkedEventCopyWith(TimelineDoneMarkedEvent value, $Res Function(TimelineDoneMarkedEvent) _then) = _$TimelineDoneMarkedEventCopyWithImpl;
@useResult
$Res call({
 String noteId
});




}
/// @nodoc
class _$TimelineDoneMarkedEventCopyWithImpl<$Res>
    implements $TimelineDoneMarkedEventCopyWith<$Res> {
  _$TimelineDoneMarkedEventCopyWithImpl(this._self, this._then);

  final TimelineDoneMarkedEvent _self;
  final $Res Function(TimelineDoneMarkedEvent) _then;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? noteId = null,}) {
  return _then(TimelineDoneMarkedEvent(
null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class TimelineNoticeDismissedEvent implements TimelineEvent {
  const TimelineNoticeDismissedEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineNoticeDismissedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'TimelineEvent.noticeDismissed()';
}


}




/// @nodoc
mixin _$TimelineState {

/// The notebook the Timeline is of; null until started.
 String? get bookId; LoadStatus get status;/// Today, as a day number.
 int get today;/// How many days the screen shows at least.
 int get minDays; TimelineZoom get zoom; TimelineGroup get group;/// Whether the notebooks inside are in the Timeline.
 bool get includeChildren;/// The group keys and parent notes whose rows are folded.
 List<String> get collapsed;/// The Timeline as the core laid it out.
 TimelineChart? get chart;/// The note whose bar is selected.
 String? get selectedId;/// Where the chart should scroll to, once; the view acts on a new one.
 TimelineScroll? get scroll;/// Why the last change did not happen.
 TimelineNotice? get notice;/// Why the Timeline could not be read.
 ApplicationError? get error;
/// Create a copy of TimelineState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineStateCopyWith<TimelineState> get copyWith => _$TimelineStateCopyWithImpl<TimelineState>(this as TimelineState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineState&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.status, status) || other.status == status)&&(identical(other.today, today) || other.today == today)&&(identical(other.minDays, minDays) || other.minDays == minDays)&&(identical(other.zoom, zoom) || other.zoom == zoom)&&(identical(other.group, group) || other.group == group)&&(identical(other.includeChildren, includeChildren) || other.includeChildren == includeChildren)&&const DeepCollectionEquality().equals(other.collapsed, collapsed)&&(identical(other.chart, chart) || other.chart == chart)&&(identical(other.selectedId, selectedId) || other.selectedId == selectedId)&&(identical(other.scroll, scroll) || other.scroll == scroll)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,bookId,status,today,minDays,zoom,group,includeChildren,const DeepCollectionEquality().hash(collapsed),chart,selectedId,scroll,notice,error);

@override
String toString() {
  return 'TimelineState(bookId: $bookId, status: $status, today: $today, minDays: $minDays, zoom: $zoom, group: $group, includeChildren: $includeChildren, collapsed: $collapsed, chart: $chart, selectedId: $selectedId, scroll: $scroll, notice: $notice, error: $error)';
}


}

/// @nodoc
abstract mixin class $TimelineStateCopyWith<$Res>  {
  factory $TimelineStateCopyWith(TimelineState value, $Res Function(TimelineState) _then) = _$TimelineStateCopyWithImpl;
@useResult
$Res call({
 String? bookId, LoadStatus status, int today, int minDays, TimelineZoom zoom, TimelineGroup group, bool includeChildren, List<String> collapsed, TimelineChart? chart, String? selectedId, TimelineScroll? scroll, TimelineNotice? notice, ApplicationError? error
});


$TimelineGroupCopyWith<$Res> get group;$TimelineScrollCopyWith<$Res>? get scroll;$ApplicationErrorCopyWith<$Res>? get error;

}
/// @nodoc
class _$TimelineStateCopyWithImpl<$Res>
    implements $TimelineStateCopyWith<$Res> {
  _$TimelineStateCopyWithImpl(this._self, this._then);

  final TimelineState _self;
  final $Res Function(TimelineState) _then;

/// Create a copy of TimelineState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = freezed,Object? status = null,Object? today = null,Object? minDays = null,Object? zoom = null,Object? group = null,Object? includeChildren = null,Object? collapsed = null,Object? chart = freezed,Object? selectedId = freezed,Object? scroll = freezed,Object? notice = freezed,Object? error = freezed,}) {
  return _then(_self.copyWith(
bookId: freezed == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LoadStatus,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as int,minDays: null == minDays ? _self.minDays : minDays // ignore: cast_nullable_to_non_nullable
as int,zoom: null == zoom ? _self.zoom : zoom // ignore: cast_nullable_to_non_nullable
as TimelineZoom,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as TimelineGroup,includeChildren: null == includeChildren ? _self.includeChildren : includeChildren // ignore: cast_nullable_to_non_nullable
as bool,collapsed: null == collapsed ? _self.collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as List<String>,chart: freezed == chart ? _self.chart : chart // ignore: cast_nullable_to_non_nullable
as TimelineChart?,selectedId: freezed == selectedId ? _self.selectedId : selectedId // ignore: cast_nullable_to_non_nullable
as String?,scroll: freezed == scroll ? _self.scroll : scroll // ignore: cast_nullable_to_non_nullable
as TimelineScroll?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as TimelineNotice?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApplicationError?,
  ));
}
/// Create a copy of TimelineState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimelineGroupCopyWith<$Res> get group {
  
  return $TimelineGroupCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}/// Create a copy of TimelineState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimelineScrollCopyWith<$Res>? get scroll {
    if (_self.scroll == null) {
    return null;
  }

  return $TimelineScrollCopyWith<$Res>(_self.scroll!, (value) {
    return _then(_self.copyWith(scroll: value));
  });
}/// Create a copy of TimelineState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApplicationErrorCopyWith<$Res>? get error {
    if (_self.error == null) {
    return null;
  }

  return $ApplicationErrorCopyWith<$Res>(_self.error!, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}


/// Adds pattern-matching-related methods to [TimelineState].
extension TimelineStatePatterns on TimelineState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimelineState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimelineState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimelineState value)  $default,){
final _that = this;
switch (_that) {
case _TimelineState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimelineState value)?  $default,){
final _that = this;
switch (_that) {
case _TimelineState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? bookId,  LoadStatus status,  int today,  int minDays,  TimelineZoom zoom,  TimelineGroup group,  bool includeChildren,  List<String> collapsed,  TimelineChart? chart,  String? selectedId,  TimelineScroll? scroll,  TimelineNotice? notice,  ApplicationError? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimelineState() when $default != null:
return $default(_that.bookId,_that.status,_that.today,_that.minDays,_that.zoom,_that.group,_that.includeChildren,_that.collapsed,_that.chart,_that.selectedId,_that.scroll,_that.notice,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? bookId,  LoadStatus status,  int today,  int minDays,  TimelineZoom zoom,  TimelineGroup group,  bool includeChildren,  List<String> collapsed,  TimelineChart? chart,  String? selectedId,  TimelineScroll? scroll,  TimelineNotice? notice,  ApplicationError? error)  $default,) {final _that = this;
switch (_that) {
case _TimelineState():
return $default(_that.bookId,_that.status,_that.today,_that.minDays,_that.zoom,_that.group,_that.includeChildren,_that.collapsed,_that.chart,_that.selectedId,_that.scroll,_that.notice,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? bookId,  LoadStatus status,  int today,  int minDays,  TimelineZoom zoom,  TimelineGroup group,  bool includeChildren,  List<String> collapsed,  TimelineChart? chart,  String? selectedId,  TimelineScroll? scroll,  TimelineNotice? notice,  ApplicationError? error)?  $default,) {final _that = this;
switch (_that) {
case _TimelineState() when $default != null:
return $default(_that.bookId,_that.status,_that.today,_that.minDays,_that.zoom,_that.group,_that.includeChildren,_that.collapsed,_that.chart,_that.selectedId,_that.scroll,_that.notice,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _TimelineState implements TimelineState {
  const _TimelineState({this.bookId, this.status = LoadStatus.loading, this.today = 0, this.minDays = 30, this.zoom = TimelineZoom.week, this.group = const TimelineGroup.none(), this.includeChildren = true, final  List<String> collapsed = const <String>[], this.chart, this.selectedId, this.scroll, this.notice, this.error}): _collapsed = collapsed;
  

/// The notebook the Timeline is of; null until started.
@override final  String? bookId;
@override@JsonKey() final  LoadStatus status;
/// Today, as a day number.
@override@JsonKey() final  int today;
/// How many days the screen shows at least.
@override@JsonKey() final  int minDays;
@override@JsonKey() final  TimelineZoom zoom;
@override@JsonKey() final  TimelineGroup group;
/// Whether the notebooks inside are in the Timeline.
@override@JsonKey() final  bool includeChildren;
/// The group keys and parent notes whose rows are folded.
 final  List<String> _collapsed;
/// The group keys and parent notes whose rows are folded.
@override@JsonKey() List<String> get collapsed {
  if (_collapsed is EqualUnmodifiableListView) return _collapsed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_collapsed);
}

/// The Timeline as the core laid it out.
@override final  TimelineChart? chart;
/// The note whose bar is selected.
@override final  String? selectedId;
/// Where the chart should scroll to, once; the view acts on a new one.
@override final  TimelineScroll? scroll;
/// Why the last change did not happen.
@override final  TimelineNotice? notice;
/// Why the Timeline could not be read.
@override final  ApplicationError? error;

/// Create a copy of TimelineState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimelineStateCopyWith<_TimelineState> get copyWith => __$TimelineStateCopyWithImpl<_TimelineState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimelineState&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.status, status) || other.status == status)&&(identical(other.today, today) || other.today == today)&&(identical(other.minDays, minDays) || other.minDays == minDays)&&(identical(other.zoom, zoom) || other.zoom == zoom)&&(identical(other.group, group) || other.group == group)&&(identical(other.includeChildren, includeChildren) || other.includeChildren == includeChildren)&&const DeepCollectionEquality().equals(other._collapsed, _collapsed)&&(identical(other.chart, chart) || other.chart == chart)&&(identical(other.selectedId, selectedId) || other.selectedId == selectedId)&&(identical(other.scroll, scroll) || other.scroll == scroll)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,bookId,status,today,minDays,zoom,group,includeChildren,const DeepCollectionEquality().hash(_collapsed),chart,selectedId,scroll,notice,error);

@override
String toString() {
  return 'TimelineState(bookId: $bookId, status: $status, today: $today, minDays: $minDays, zoom: $zoom, group: $group, includeChildren: $includeChildren, collapsed: $collapsed, chart: $chart, selectedId: $selectedId, scroll: $scroll, notice: $notice, error: $error)';
}


}

/// @nodoc
abstract mixin class _$TimelineStateCopyWith<$Res> implements $TimelineStateCopyWith<$Res> {
  factory _$TimelineStateCopyWith(_TimelineState value, $Res Function(_TimelineState) _then) = __$TimelineStateCopyWithImpl;
@override @useResult
$Res call({
 String? bookId, LoadStatus status, int today, int minDays, TimelineZoom zoom, TimelineGroup group, bool includeChildren, List<String> collapsed, TimelineChart? chart, String? selectedId, TimelineScroll? scroll, TimelineNotice? notice, ApplicationError? error
});


@override $TimelineGroupCopyWith<$Res> get group;@override $TimelineScrollCopyWith<$Res>? get scroll;@override $ApplicationErrorCopyWith<$Res>? get error;

}
/// @nodoc
class __$TimelineStateCopyWithImpl<$Res>
    implements _$TimelineStateCopyWith<$Res> {
  __$TimelineStateCopyWithImpl(this._self, this._then);

  final _TimelineState _self;
  final $Res Function(_TimelineState) _then;

/// Create a copy of TimelineState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = freezed,Object? status = null,Object? today = null,Object? minDays = null,Object? zoom = null,Object? group = null,Object? includeChildren = null,Object? collapsed = null,Object? chart = freezed,Object? selectedId = freezed,Object? scroll = freezed,Object? notice = freezed,Object? error = freezed,}) {
  return _then(_TimelineState(
bookId: freezed == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LoadStatus,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as int,minDays: null == minDays ? _self.minDays : minDays // ignore: cast_nullable_to_non_nullable
as int,zoom: null == zoom ? _self.zoom : zoom // ignore: cast_nullable_to_non_nullable
as TimelineZoom,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as TimelineGroup,includeChildren: null == includeChildren ? _self.includeChildren : includeChildren // ignore: cast_nullable_to_non_nullable
as bool,collapsed: null == collapsed ? _self._collapsed : collapsed // ignore: cast_nullable_to_non_nullable
as List<String>,chart: freezed == chart ? _self.chart : chart // ignore: cast_nullable_to_non_nullable
as TimelineChart?,selectedId: freezed == selectedId ? _self.selectedId : selectedId // ignore: cast_nullable_to_non_nullable
as String?,scroll: freezed == scroll ? _self.scroll : scroll // ignore: cast_nullable_to_non_nullable
as TimelineScroll?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as TimelineNotice?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApplicationError?,
  ));
}

/// Create a copy of TimelineState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimelineGroupCopyWith<$Res> get group {
  
  return $TimelineGroupCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}/// Create a copy of TimelineState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimelineScrollCopyWith<$Res>? get scroll {
    if (_self.scroll == null) {
    return null;
  }

  return $TimelineScrollCopyWith<$Res>(_self.scroll!, (value) {
    return _then(_self.copyWith(scroll: value));
  });
}/// Create a copy of TimelineState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApplicationErrorCopyWith<$Res>? get error {
    if (_self.error == null) {
    return null;
  }

  return $ApplicationErrorCopyWith<$Res>(_self.error!, (value) {
    return _then(_self.copyWith(error: value));
  });
}
}

// dart format on
