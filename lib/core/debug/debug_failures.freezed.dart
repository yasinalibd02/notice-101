// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debug_failures.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DebugFailures {

 bool get failNextLoad; bool get failNextSave;
/// Create a copy of DebugFailures
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebugFailuresCopyWith<DebugFailures> get copyWith => _$DebugFailuresCopyWithImpl<DebugFailures>(this as DebugFailures, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DebugFailures;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebugFailures&&(identical(other.failNextLoad, _this.failNextLoad) || other.failNextLoad == _this.failNextLoad)&&(identical(other.failNextSave, _this.failNextSave) || other.failNextSave == _this.failNextSave));
}


@override
int get hashCode {
  final _this = this as DebugFailures;
  return Object.hash(runtimeType,_this.failNextLoad,_this.failNextSave);
}

@override
String toString() {
  final _this = this as DebugFailures;
  return 'DebugFailures(failNextLoad: ${_this.failNextLoad}, failNextSave: ${_this.failNextSave})';
}


}

/// @nodoc
abstract mixin class $DebugFailuresCopyWith<$Res>  {
  factory $DebugFailuresCopyWith(DebugFailures value, $Res Function(DebugFailures) _then) = _$DebugFailuresCopyWithImpl;
@useResult
$Res call({
 bool failNextLoad, bool failNextSave
});




}
/// @nodoc
class _$DebugFailuresCopyWithImpl<$Res>
    implements $DebugFailuresCopyWith<$Res> {
  _$DebugFailuresCopyWithImpl(this._self, this._then);

  final DebugFailures _self;
  final $Res Function(DebugFailures) _then;

/// Create a copy of DebugFailures
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? failNextLoad = null,Object? failNextSave = null,}) {
  return _then(DebugFailures(
failNextLoad: null == failNextLoad ? _self.failNextLoad : failNextLoad // ignore: cast_nullable_to_non_nullable
as bool,failNextSave: null == failNextSave ? _self.failNextSave : failNextSave // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DebugFailures].
extension DebugFailuresPatterns on DebugFailures {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebugFailures value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebugFailures() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebugFailures value)  $default,){
final _that = this;
switch (_that) {
case _DebugFailures():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebugFailures value)?  $default,){
final _that = this;
switch (_that) {
case _DebugFailures() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool failNextLoad,  bool failNextSave)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebugFailures() when $default != null:
return $default(_that.failNextLoad,_that.failNextSave);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool failNextLoad,  bool failNextSave)  $default,) {final _that = this;
switch (_that) {
case _DebugFailures():
return $default(_that.failNextLoad,_that.failNextSave);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool failNextLoad,  bool failNextSave)?  $default,) {final _that = this;
switch (_that) {
case _DebugFailures() when $default != null:
return $default(_that.failNextLoad,_that.failNextSave);case _:
  return null;

}
}

}

/// @nodoc


class _DebugFailures implements DebugFailures {
  const _DebugFailures({this.failNextLoad = false, this.failNextSave = false});
  

@override@JsonKey() final  bool failNextLoad;
@override@JsonKey() final  bool failNextSave;

/// Create a copy of DebugFailures
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebugFailuresCopyWith<_DebugFailures> get copyWith => __$DebugFailuresCopyWithImpl<_DebugFailures>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebugFailures&&(identical(other.failNextLoad, failNextLoad) || other.failNextLoad == failNextLoad)&&(identical(other.failNextSave, failNextSave) || other.failNextSave == failNextSave));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failNextLoad,failNextSave);
}

@override
String toString() {
    return 'DebugFailures(failNextLoad: $failNextLoad, failNextSave: $failNextSave)';
}


}

/// @nodoc
abstract mixin class _$DebugFailuresCopyWith<$Res> implements $DebugFailuresCopyWith<$Res> {
  factory _$DebugFailuresCopyWith(_DebugFailures value, $Res Function(_DebugFailures) _then) = __$DebugFailuresCopyWithImpl;
@override @useResult
$Res call({
 bool failNextLoad, bool failNextSave
});




}
/// @nodoc
class __$DebugFailuresCopyWithImpl<$Res>
    implements _$DebugFailuresCopyWith<$Res> {
  __$DebugFailuresCopyWithImpl(this._self, this._then);

  final _DebugFailures _self;
  final $Res Function(_DebugFailures) _then;

/// Create a copy of DebugFailures
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failNextLoad = null,Object? failNextSave = null,}) {
  return _then(_DebugFailures(
failNextLoad: null == failNextLoad ? _self.failNextLoad : failNextLoad // ignore: cast_nullable_to_non_nullable
as bool,failNextSave: null == failNextSave ? _self.failNextSave : failNextSave // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
