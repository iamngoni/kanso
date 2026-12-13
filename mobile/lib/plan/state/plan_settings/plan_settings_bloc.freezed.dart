// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plan_settings_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlanSettingsEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanSettingsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PlanSettingsEvent()';
}


}

/// @nodoc
class $PlanSettingsEventCopyWith<$Res>  {
$PlanSettingsEventCopyWith(PlanSettingsEvent _, $Res Function(PlanSettingsEvent) __);
}


/// Adds pattern-matching-related methods to [PlanSettingsEvent].
extension PlanSettingsEventPatterns on PlanSettingsEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PlanSettingsStartedEvent value)?  started,TResult Function( PlanSettingsPickChangedEvent value)?  pickChanged,TResult Function( PlanSettingsDoneKeyChangedEvent value)?  doneKeyChanged,TResult Function( PlanSettingsDoneValueToggledEvent value)?  doneValueToggled,TResult Function( PlanSettingsUsualNamesEvent value)?  usualNames,TResult Function( PlanSettingsSavedEvent value)?  saved,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PlanSettingsStartedEvent() when started != null:
return started(_that);case PlanSettingsPickChangedEvent() when pickChanged != null:
return pickChanged(_that);case PlanSettingsDoneKeyChangedEvent() when doneKeyChanged != null:
return doneKeyChanged(_that);case PlanSettingsDoneValueToggledEvent() when doneValueToggled != null:
return doneValueToggled(_that);case PlanSettingsUsualNamesEvent() when usualNames != null:
return usualNames(_that);case PlanSettingsSavedEvent() when saved != null:
return saved(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PlanSettingsStartedEvent value)  started,required TResult Function( PlanSettingsPickChangedEvent value)  pickChanged,required TResult Function( PlanSettingsDoneKeyChangedEvent value)  doneKeyChanged,required TResult Function( PlanSettingsDoneValueToggledEvent value)  doneValueToggled,required TResult Function( PlanSettingsUsualNamesEvent value)  usualNames,required TResult Function( PlanSettingsSavedEvent value)  saved,}){
final _that = this;
switch (_that) {
case PlanSettingsStartedEvent():
return started(_that);case PlanSettingsPickChangedEvent():
return pickChanged(_that);case PlanSettingsDoneKeyChangedEvent():
return doneKeyChanged(_that);case PlanSettingsDoneValueToggledEvent():
return doneValueToggled(_that);case PlanSettingsUsualNamesEvent():
return usualNames(_that);case PlanSettingsSavedEvent():
return saved(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PlanSettingsStartedEvent value)?  started,TResult? Function( PlanSettingsPickChangedEvent value)?  pickChanged,TResult? Function( PlanSettingsDoneKeyChangedEvent value)?  doneKeyChanged,TResult? Function( PlanSettingsDoneValueToggledEvent value)?  doneValueToggled,TResult? Function( PlanSettingsUsualNamesEvent value)?  usualNames,TResult? Function( PlanSettingsSavedEvent value)?  saved,}){
final _that = this;
switch (_that) {
case PlanSettingsStartedEvent() when started != null:
return started(_that);case PlanSettingsPickChangedEvent() when pickChanged != null:
return pickChanged(_that);case PlanSettingsDoneKeyChangedEvent() when doneKeyChanged != null:
return doneKeyChanged(_that);case PlanSettingsDoneValueToggledEvent() when doneValueToggled != null:
return doneValueToggled(_that);case PlanSettingsUsualNamesEvent() when usualNames != null:
return usualNames(_that);case PlanSettingsSavedEvent() when saved != null:
return saved(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String bookId)?  started,TResult Function( PlanRole role,  PlanPick pick)?  pickChanged,TResult Function( String? key)?  doneKeyChanged,TResult Function( String value)?  doneValueToggled,TResult Function()?  usualNames,TResult Function()?  saved,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PlanSettingsStartedEvent() when started != null:
return started(_that.bookId);case PlanSettingsPickChangedEvent() when pickChanged != null:
return pickChanged(_that.role,_that.pick);case PlanSettingsDoneKeyChangedEvent() when doneKeyChanged != null:
return doneKeyChanged(_that.key);case PlanSettingsDoneValueToggledEvent() when doneValueToggled != null:
return doneValueToggled(_that.value);case PlanSettingsUsualNamesEvent() when usualNames != null:
return usualNames();case PlanSettingsSavedEvent() when saved != null:
return saved();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String bookId)  started,required TResult Function( PlanRole role,  PlanPick pick)  pickChanged,required TResult Function( String? key)  doneKeyChanged,required TResult Function( String value)  doneValueToggled,required TResult Function()  usualNames,required TResult Function()  saved,}) {final _that = this;
switch (_that) {
case PlanSettingsStartedEvent():
return started(_that.bookId);case PlanSettingsPickChangedEvent():
return pickChanged(_that.role,_that.pick);case PlanSettingsDoneKeyChangedEvent():
return doneKeyChanged(_that.key);case PlanSettingsDoneValueToggledEvent():
return doneValueToggled(_that.value);case PlanSettingsUsualNamesEvent():
return usualNames();case PlanSettingsSavedEvent():
return saved();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String bookId)?  started,TResult? Function( PlanRole role,  PlanPick pick)?  pickChanged,TResult? Function( String? key)?  doneKeyChanged,TResult? Function( String value)?  doneValueToggled,TResult? Function()?  usualNames,TResult? Function()?  saved,}) {final _that = this;
switch (_that) {
case PlanSettingsStartedEvent() when started != null:
return started(_that.bookId);case PlanSettingsPickChangedEvent() when pickChanged != null:
return pickChanged(_that.role,_that.pick);case PlanSettingsDoneKeyChangedEvent() when doneKeyChanged != null:
return doneKeyChanged(_that.key);case PlanSettingsDoneValueToggledEvent() when doneValueToggled != null:
return doneValueToggled(_that.value);case PlanSettingsUsualNamesEvent() when usualNames != null:
return usualNames();case PlanSettingsSavedEvent() when saved != null:
return saved();case _:
  return null;

}
}

}

/// @nodoc


class PlanSettingsStartedEvent implements PlanSettingsEvent {
  const PlanSettingsStartedEvent(this.bookId);
  

 final  String bookId;

/// Create a copy of PlanSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanSettingsStartedEventCopyWith<PlanSettingsStartedEvent> get copyWith => _$PlanSettingsStartedEventCopyWithImpl<PlanSettingsStartedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanSettingsStartedEvent&&(identical(other.bookId, bookId) || other.bookId == bookId));
}


@override
int get hashCode => Object.hash(runtimeType,bookId);

@override
String toString() {
  return 'PlanSettingsEvent.started(bookId: $bookId)';
}


}

/// @nodoc
abstract mixin class $PlanSettingsStartedEventCopyWith<$Res> implements $PlanSettingsEventCopyWith<$Res> {
  factory $PlanSettingsStartedEventCopyWith(PlanSettingsStartedEvent value, $Res Function(PlanSettingsStartedEvent) _then) = _$PlanSettingsStartedEventCopyWithImpl;
@useResult
$Res call({
 String bookId
});




}
/// @nodoc
class _$PlanSettingsStartedEventCopyWithImpl<$Res>
    implements $PlanSettingsStartedEventCopyWith<$Res> {
  _$PlanSettingsStartedEventCopyWithImpl(this._self, this._then);

  final PlanSettingsStartedEvent _self;
  final $Res Function(PlanSettingsStartedEvent) _then;

/// Create a copy of PlanSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? bookId = null,}) {
  return _then(PlanSettingsStartedEvent(
null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PlanSettingsPickChangedEvent implements PlanSettingsEvent {
  const PlanSettingsPickChangedEvent({required this.role, required this.pick});
  

 final  PlanRole role;
 final  PlanPick pick;

/// Create a copy of PlanSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanSettingsPickChangedEventCopyWith<PlanSettingsPickChangedEvent> get copyWith => _$PlanSettingsPickChangedEventCopyWithImpl<PlanSettingsPickChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanSettingsPickChangedEvent&&(identical(other.role, role) || other.role == role)&&(identical(other.pick, pick) || other.pick == pick));
}


@override
int get hashCode => Object.hash(runtimeType,role,pick);

@override
String toString() {
  return 'PlanSettingsEvent.pickChanged(role: $role, pick: $pick)';
}


}

/// @nodoc
abstract mixin class $PlanSettingsPickChangedEventCopyWith<$Res> implements $PlanSettingsEventCopyWith<$Res> {
  factory $PlanSettingsPickChangedEventCopyWith(PlanSettingsPickChangedEvent value, $Res Function(PlanSettingsPickChangedEvent) _then) = _$PlanSettingsPickChangedEventCopyWithImpl;
@useResult
$Res call({
 PlanRole role, PlanPick pick
});


$PlanPickCopyWith<$Res> get pick;

}
/// @nodoc
class _$PlanSettingsPickChangedEventCopyWithImpl<$Res>
    implements $PlanSettingsPickChangedEventCopyWith<$Res> {
  _$PlanSettingsPickChangedEventCopyWithImpl(this._self, this._then);

  final PlanSettingsPickChangedEvent _self;
  final $Res Function(PlanSettingsPickChangedEvent) _then;

/// Create a copy of PlanSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? role = null,Object? pick = null,}) {
  return _then(PlanSettingsPickChangedEvent(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as PlanRole,pick: null == pick ? _self.pick : pick // ignore: cast_nullable_to_non_nullable
as PlanPick,
  ));
}

/// Create a copy of PlanSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanPickCopyWith<$Res> get pick {
  
  return $PlanPickCopyWith<$Res>(_self.pick, (value) {
    return _then(_self.copyWith(pick: value));
  });
}
}

/// @nodoc


class PlanSettingsDoneKeyChangedEvent implements PlanSettingsEvent {
  const PlanSettingsDoneKeyChangedEvent(this.key);
  

 final  String? key;

/// Create a copy of PlanSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanSettingsDoneKeyChangedEventCopyWith<PlanSettingsDoneKeyChangedEvent> get copyWith => _$PlanSettingsDoneKeyChangedEventCopyWithImpl<PlanSettingsDoneKeyChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanSettingsDoneKeyChangedEvent&&(identical(other.key, key) || other.key == key));
}


@override
int get hashCode => Object.hash(runtimeType,key);

@override
String toString() {
  return 'PlanSettingsEvent.doneKeyChanged(key: $key)';
}


}

/// @nodoc
abstract mixin class $PlanSettingsDoneKeyChangedEventCopyWith<$Res> implements $PlanSettingsEventCopyWith<$Res> {
  factory $PlanSettingsDoneKeyChangedEventCopyWith(PlanSettingsDoneKeyChangedEvent value, $Res Function(PlanSettingsDoneKeyChangedEvent) _then) = _$PlanSettingsDoneKeyChangedEventCopyWithImpl;
@useResult
$Res call({
 String? key
});




}
/// @nodoc
class _$PlanSettingsDoneKeyChangedEventCopyWithImpl<$Res>
    implements $PlanSettingsDoneKeyChangedEventCopyWith<$Res> {
  _$PlanSettingsDoneKeyChangedEventCopyWithImpl(this._self, this._then);

  final PlanSettingsDoneKeyChangedEvent _self;
  final $Res Function(PlanSettingsDoneKeyChangedEvent) _then;

/// Create a copy of PlanSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = freezed,}) {
  return _then(PlanSettingsDoneKeyChangedEvent(
freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class PlanSettingsDoneValueToggledEvent implements PlanSettingsEvent {
  const PlanSettingsDoneValueToggledEvent(this.value);
  

 final  String value;

/// Create a copy of PlanSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanSettingsDoneValueToggledEventCopyWith<PlanSettingsDoneValueToggledEvent> get copyWith => _$PlanSettingsDoneValueToggledEventCopyWithImpl<PlanSettingsDoneValueToggledEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanSettingsDoneValueToggledEvent&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode => Object.hash(runtimeType,value);

@override
String toString() {
  return 'PlanSettingsEvent.doneValueToggled(value: $value)';
}


}

/// @nodoc
abstract mixin class $PlanSettingsDoneValueToggledEventCopyWith<$Res> implements $PlanSettingsEventCopyWith<$Res> {
  factory $PlanSettingsDoneValueToggledEventCopyWith(PlanSettingsDoneValueToggledEvent value, $Res Function(PlanSettingsDoneValueToggledEvent) _then) = _$PlanSettingsDoneValueToggledEventCopyWithImpl;
@useResult
$Res call({
 String value
});




}
/// @nodoc
class _$PlanSettingsDoneValueToggledEventCopyWithImpl<$Res>
    implements $PlanSettingsDoneValueToggledEventCopyWith<$Res> {
  _$PlanSettingsDoneValueToggledEventCopyWithImpl(this._self, this._then);

  final PlanSettingsDoneValueToggledEvent _self;
  final $Res Function(PlanSettingsDoneValueToggledEvent) _then;

/// Create a copy of PlanSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(PlanSettingsDoneValueToggledEvent(
null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PlanSettingsUsualNamesEvent implements PlanSettingsEvent {
  const PlanSettingsUsualNamesEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanSettingsUsualNamesEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PlanSettingsEvent.usualNames()';
}


}




/// @nodoc


class PlanSettingsSavedEvent implements PlanSettingsEvent {
  const PlanSettingsSavedEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanSettingsSavedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PlanSettingsEvent.saved()';
}


}




/// @nodoc
mixin _$PlanSettingsState {

/// The notebook the sheet is of; null until started.
 String? get bookId; LoadStatus get status;/// The rows as the core has them.
 PlanSettings? get settings;/// What each role is set to now, edits included.
 Map<PlanRole, PlanPick> get picks;/// The select the done rule reads now, and the values that count.
 String? get doneKey; List<String> get doneValues;/// Whether a save is under way.
 bool get saving;/// Whether the save went through: the sheet closes.
 bool get saved;/// Why reading or saving failed.
 ApplicationError? get error;
/// Create a copy of PlanSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanSettingsStateCopyWith<PlanSettingsState> get copyWith => _$PlanSettingsStateCopyWithImpl<PlanSettingsState>(this as PlanSettingsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanSettingsState&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.status, status) || other.status == status)&&(identical(other.settings, settings) || other.settings == settings)&&const DeepCollectionEquality().equals(other.picks, picks)&&(identical(other.doneKey, doneKey) || other.doneKey == doneKey)&&const DeepCollectionEquality().equals(other.doneValues, doneValues)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,bookId,status,settings,const DeepCollectionEquality().hash(picks),doneKey,const DeepCollectionEquality().hash(doneValues),saving,saved,error);

@override
String toString() {
  return 'PlanSettingsState(bookId: $bookId, status: $status, settings: $settings, picks: $picks, doneKey: $doneKey, doneValues: $doneValues, saving: $saving, saved: $saved, error: $error)';
}


}

/// @nodoc
abstract mixin class $PlanSettingsStateCopyWith<$Res>  {
  factory $PlanSettingsStateCopyWith(PlanSettingsState value, $Res Function(PlanSettingsState) _then) = _$PlanSettingsStateCopyWithImpl;
@useResult
$Res call({
 String? bookId, LoadStatus status, PlanSettings? settings, Map<PlanRole, PlanPick> picks, String? doneKey, List<String> doneValues, bool saving, bool saved, ApplicationError? error
});


$ApplicationErrorCopyWith<$Res>? get error;

}
/// @nodoc
class _$PlanSettingsStateCopyWithImpl<$Res>
    implements $PlanSettingsStateCopyWith<$Res> {
  _$PlanSettingsStateCopyWithImpl(this._self, this._then);

  final PlanSettingsState _self;
  final $Res Function(PlanSettingsState) _then;

/// Create a copy of PlanSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = freezed,Object? status = null,Object? settings = freezed,Object? picks = null,Object? doneKey = freezed,Object? doneValues = null,Object? saving = null,Object? saved = null,Object? error = freezed,}) {
  return _then(_self.copyWith(
bookId: freezed == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LoadStatus,settings: freezed == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as PlanSettings?,picks: null == picks ? _self.picks : picks // ignore: cast_nullable_to_non_nullable
as Map<PlanRole, PlanPick>,doneKey: freezed == doneKey ? _self.doneKey : doneKey // ignore: cast_nullable_to_non_nullable
as String?,doneValues: null == doneValues ? _self.doneValues : doneValues // ignore: cast_nullable_to_non_nullable
as List<String>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApplicationError?,
  ));
}
/// Create a copy of PlanSettingsState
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


/// Adds pattern-matching-related methods to [PlanSettingsState].
extension PlanSettingsStatePatterns on PlanSettingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanSettingsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanSettingsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanSettingsState value)  $default,){
final _that = this;
switch (_that) {
case _PlanSettingsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanSettingsState value)?  $default,){
final _that = this;
switch (_that) {
case _PlanSettingsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? bookId,  LoadStatus status,  PlanSettings? settings,  Map<PlanRole, PlanPick> picks,  String? doneKey,  List<String> doneValues,  bool saving,  bool saved,  ApplicationError? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanSettingsState() when $default != null:
return $default(_that.bookId,_that.status,_that.settings,_that.picks,_that.doneKey,_that.doneValues,_that.saving,_that.saved,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? bookId,  LoadStatus status,  PlanSettings? settings,  Map<PlanRole, PlanPick> picks,  String? doneKey,  List<String> doneValues,  bool saving,  bool saved,  ApplicationError? error)  $default,) {final _that = this;
switch (_that) {
case _PlanSettingsState():
return $default(_that.bookId,_that.status,_that.settings,_that.picks,_that.doneKey,_that.doneValues,_that.saving,_that.saved,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? bookId,  LoadStatus status,  PlanSettings? settings,  Map<PlanRole, PlanPick> picks,  String? doneKey,  List<String> doneValues,  bool saving,  bool saved,  ApplicationError? error)?  $default,) {final _that = this;
switch (_that) {
case _PlanSettingsState() when $default != null:
return $default(_that.bookId,_that.status,_that.settings,_that.picks,_that.doneKey,_that.doneValues,_that.saving,_that.saved,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _PlanSettingsState implements PlanSettingsState {
  const _PlanSettingsState({this.bookId, this.status = LoadStatus.loading, this.settings, final  Map<PlanRole, PlanPick> picks = const <PlanRole, PlanPick>{}, this.doneKey, final  List<String> doneValues = const <String>[], this.saving = false, this.saved = false, this.error}): _picks = picks,_doneValues = doneValues;
  

/// The notebook the sheet is of; null until started.
@override final  String? bookId;
@override@JsonKey() final  LoadStatus status;
/// The rows as the core has them.
@override final  PlanSettings? settings;
/// What each role is set to now, edits included.
 final  Map<PlanRole, PlanPick> _picks;
/// What each role is set to now, edits included.
@override@JsonKey() Map<PlanRole, PlanPick> get picks {
  if (_picks is EqualUnmodifiableMapView) return _picks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_picks);
}

/// The select the done rule reads now, and the values that count.
@override final  String? doneKey;
 final  List<String> _doneValues;
@override@JsonKey() List<String> get doneValues {
  if (_doneValues is EqualUnmodifiableListView) return _doneValues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_doneValues);
}

/// Whether a save is under way.
@override@JsonKey() final  bool saving;
/// Whether the save went through: the sheet closes.
@override@JsonKey() final  bool saved;
/// Why reading or saving failed.
@override final  ApplicationError? error;

/// Create a copy of PlanSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanSettingsStateCopyWith<_PlanSettingsState> get copyWith => __$PlanSettingsStateCopyWithImpl<_PlanSettingsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanSettingsState&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.status, status) || other.status == status)&&(identical(other.settings, settings) || other.settings == settings)&&const DeepCollectionEquality().equals(other._picks, _picks)&&(identical(other.doneKey, doneKey) || other.doneKey == doneKey)&&const DeepCollectionEquality().equals(other._doneValues, _doneValues)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,bookId,status,settings,const DeepCollectionEquality().hash(_picks),doneKey,const DeepCollectionEquality().hash(_doneValues),saving,saved,error);

@override
String toString() {
  return 'PlanSettingsState(bookId: $bookId, status: $status, settings: $settings, picks: $picks, doneKey: $doneKey, doneValues: $doneValues, saving: $saving, saved: $saved, error: $error)';
}


}

/// @nodoc
abstract mixin class _$PlanSettingsStateCopyWith<$Res> implements $PlanSettingsStateCopyWith<$Res> {
  factory _$PlanSettingsStateCopyWith(_PlanSettingsState value, $Res Function(_PlanSettingsState) _then) = __$PlanSettingsStateCopyWithImpl;
@override @useResult
$Res call({
 String? bookId, LoadStatus status, PlanSettings? settings, Map<PlanRole, PlanPick> picks, String? doneKey, List<String> doneValues, bool saving, bool saved, ApplicationError? error
});


@override $ApplicationErrorCopyWith<$Res>? get error;

}
/// @nodoc
class __$PlanSettingsStateCopyWithImpl<$Res>
    implements _$PlanSettingsStateCopyWith<$Res> {
  __$PlanSettingsStateCopyWithImpl(this._self, this._then);

  final _PlanSettingsState _self;
  final $Res Function(_PlanSettingsState) _then;

/// Create a copy of PlanSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = freezed,Object? status = null,Object? settings = freezed,Object? picks = null,Object? doneKey = freezed,Object? doneValues = null,Object? saving = null,Object? saved = null,Object? error = freezed,}) {
  return _then(_PlanSettingsState(
bookId: freezed == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LoadStatus,settings: freezed == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as PlanSettings?,picks: null == picks ? _self._picks : picks // ignore: cast_nullable_to_non_nullable
as Map<PlanRole, PlanPick>,doneKey: freezed == doneKey ? _self.doneKey : doneKey // ignore: cast_nullable_to_non_nullable
as String?,doneValues: null == doneValues ? _self._doneValues : doneValues // ignore: cast_nullable_to_non_nullable
as List<String>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApplicationError?,
  ));
}

/// Create a copy of PlanSettingsState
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
