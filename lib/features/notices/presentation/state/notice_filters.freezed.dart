// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_filters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeFilters {

 NoticeFilter get readFilter;/// Null means every category.
 NoticeCategory? get category;
/// Create a copy of NoticeFilters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeFiltersCopyWith<NoticeFilters> get copyWith => _$NoticeFiltersCopyWithImpl<NoticeFilters>(this as NoticeFilters, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticeFilters;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeFilters&&(identical(other.readFilter, _this.readFilter) || other.readFilter == _this.readFilter)&&(identical(other.category, _this.category) || other.category == _this.category));
}


@override
int get hashCode {
  final _this = this as NoticeFilters;
  return Object.hash(runtimeType,_this.readFilter,_this.category);
}

@override
String toString() {
  final _this = this as NoticeFilters;
  return 'NoticeFilters(readFilter: ${_this.readFilter}, category: ${_this.category})';
}


}

/// @nodoc
abstract mixin class $NoticeFiltersCopyWith<$Res>  {
  factory $NoticeFiltersCopyWith(NoticeFilters value, $Res Function(NoticeFilters) _then) = _$NoticeFiltersCopyWithImpl;
@useResult
$Res call({
 NoticeFilter readFilter, NoticeCategory? category
});




}
/// @nodoc
class _$NoticeFiltersCopyWithImpl<$Res>
    implements $NoticeFiltersCopyWith<$Res> {
  _$NoticeFiltersCopyWithImpl(this._self, this._then);

  final NoticeFilters _self;
  final $Res Function(NoticeFilters) _then;

/// Create a copy of NoticeFilters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? readFilter = null,Object? category = freezed,}) {
  return _then(NoticeFilters(
readFilter: null == readFilter ? _self.readFilter : readFilter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeFilters].
extension NoticeFiltersPatterns on NoticeFilters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeFilters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeFilters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeFilters value)  $default,){
final _that = this;
switch (_that) {
case _NoticeFilters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeFilters value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeFilters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NoticeFilter readFilter,  NoticeCategory? category)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeFilters() when $default != null:
return $default(_that.readFilter,_that.category);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NoticeFilter readFilter,  NoticeCategory? category)  $default,) {final _that = this;
switch (_that) {
case _NoticeFilters():
return $default(_that.readFilter,_that.category);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NoticeFilter readFilter,  NoticeCategory? category)?  $default,) {final _that = this;
switch (_that) {
case _NoticeFilters() when $default != null:
return $default(_that.readFilter,_that.category);case _:
  return null;

}
}

}

/// @nodoc


class _NoticeFilters implements NoticeFilters {
  const _NoticeFilters({this.readFilter = NoticeFilter.all, this.category});
  

@override@JsonKey() final  NoticeFilter readFilter;
/// Null means every category.
@override final  NoticeCategory? category;

/// Create a copy of NoticeFilters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeFiltersCopyWith<_NoticeFilters> get copyWith => __$NoticeFiltersCopyWithImpl<_NoticeFilters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeFilters&&(identical(other.readFilter, readFilter) || other.readFilter == readFilter)&&(identical(other.category, category) || other.category == category));
}


@override
int get hashCode {
    return Object.hash(runtimeType,readFilter,category);
}

@override
String toString() {
    return 'NoticeFilters(readFilter: $readFilter, category: $category)';
}


}

/// @nodoc
abstract mixin class _$NoticeFiltersCopyWith<$Res> implements $NoticeFiltersCopyWith<$Res> {
  factory _$NoticeFiltersCopyWith(_NoticeFilters value, $Res Function(_NoticeFilters) _then) = __$NoticeFiltersCopyWithImpl;
@override @useResult
$Res call({
 NoticeFilter readFilter, NoticeCategory? category
});




}
/// @nodoc
class __$NoticeFiltersCopyWithImpl<$Res>
    implements _$NoticeFiltersCopyWith<$Res> {
  __$NoticeFiltersCopyWithImpl(this._self, this._then);

  final _NoticeFilters _self;
  final $Res Function(_NoticeFilters) _then;

/// Create a copy of NoticeFilters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? readFilter = null,Object? category = freezed,}) {
  return _then(_NoticeFilters(
readFilter: null == readFilter ? _self.readFilter : readFilter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,
  ));
}


}

// dart format on
