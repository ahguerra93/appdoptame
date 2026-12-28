// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'adopter_adoptions_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdopterAdoptionsLoaded {

 List<AdopterAdoptionRequest> get entries; bool get hasMore; AdopterAdoptionLoadStatus get status;
/// Create a copy of AdopterAdoptionsLoaded
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdopterAdoptionsLoadedCopyWith<AdopterAdoptionsLoaded> get copyWith => _$AdopterAdoptionsLoadedCopyWithImpl<AdopterAdoptionsLoaded>(this as AdopterAdoptionsLoaded, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdopterAdoptionsLoaded;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdopterAdoptionsLoaded&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.status, _this.status) || other.status == _this.status));
}


@override
int get hashCode {
  final _this = this as AdopterAdoptionsLoaded;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.entries),_this.hasMore,_this.status);
}

@override
String toString() {
  final _this = this as AdopterAdoptionsLoaded;
  return 'AdopterAdoptionsLoaded(entries: ${_this.entries}, hasMore: ${_this.hasMore}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $AdopterAdoptionsLoadedCopyWith<$Res>  {
  factory $AdopterAdoptionsLoadedCopyWith(AdopterAdoptionsLoaded value, $Res Function(AdopterAdoptionsLoaded) _then) = _$AdopterAdoptionsLoadedCopyWithImpl;
@useResult
$Res call({
 List<AdopterAdoptionRequest> entries, bool hasMore, AdopterAdoptionLoadStatus status
});




}
/// @nodoc
class _$AdopterAdoptionsLoadedCopyWithImpl<$Res>
    implements $AdopterAdoptionsLoadedCopyWith<$Res> {
  _$AdopterAdoptionsLoadedCopyWithImpl(this._self, this._then);

  final AdopterAdoptionsLoaded _self;
  final $Res Function(AdopterAdoptionsLoaded) _then;

/// Create a copy of AdopterAdoptionsLoaded
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,Object? hasMore = null,Object? status = null,}) {
  return _then(AdopterAdoptionsLoaded(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<AdopterAdoptionRequest>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdopterAdoptionLoadStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [AdopterAdoptionsLoaded].
extension AdopterAdoptionsLoadedPatterns on AdopterAdoptionsLoaded {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdopterAdoptionsLoaded value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdopterAdoptionsLoaded() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdopterAdoptionsLoaded value)  $default,){
final _that = this;
switch (_that) {
case _AdopterAdoptionsLoaded():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdopterAdoptionsLoaded value)?  $default,){
final _that = this;
switch (_that) {
case _AdopterAdoptionsLoaded() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AdopterAdoptionRequest> entries,  bool hasMore,  AdopterAdoptionLoadStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdopterAdoptionsLoaded() when $default != null:
return $default(_that.entries,_that.hasMore,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AdopterAdoptionRequest> entries,  bool hasMore,  AdopterAdoptionLoadStatus status)  $default,) {final _that = this;
switch (_that) {
case _AdopterAdoptionsLoaded():
return $default(_that.entries,_that.hasMore,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AdopterAdoptionRequest> entries,  bool hasMore,  AdopterAdoptionLoadStatus status)?  $default,) {final _that = this;
switch (_that) {
case _AdopterAdoptionsLoaded() when $default != null:
return $default(_that.entries,_that.hasMore,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _AdopterAdoptionsLoaded extends AdopterAdoptionsLoaded {
  const _AdopterAdoptionsLoaded({required  List<AdopterAdoptionRequest> entries, required this.hasMore, this.status = AdopterAdoptionLoadStatus.idle}): _entries = entries,super._();
  

 final  List<AdopterAdoptionRequest> _entries;
@override List<AdopterAdoptionRequest> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

@override final  bool hasMore;
@override@JsonKey() final  AdopterAdoptionLoadStatus status;

/// Create a copy of AdopterAdoptionsLoaded
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdopterAdoptionsLoadedCopyWith<_AdopterAdoptionsLoaded> get copyWith => __$AdopterAdoptionsLoadedCopyWithImpl<_AdopterAdoptionsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdopterAdoptionsLoaded&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),hasMore,status);
}

@override
String toString() {
    return 'AdopterAdoptionsLoaded(entries: $entries, hasMore: $hasMore, status: $status)';
}


}

/// @nodoc
abstract mixin class _$AdopterAdoptionsLoadedCopyWith<$Res> implements $AdopterAdoptionsLoadedCopyWith<$Res> {
  factory _$AdopterAdoptionsLoadedCopyWith(_AdopterAdoptionsLoaded value, $Res Function(_AdopterAdoptionsLoaded) _then) = __$AdopterAdoptionsLoadedCopyWithImpl;
@override @useResult
$Res call({
 List<AdopterAdoptionRequest> entries, bool hasMore, AdopterAdoptionLoadStatus status
});




}
/// @nodoc
class __$AdopterAdoptionsLoadedCopyWithImpl<$Res>
    implements _$AdopterAdoptionsLoadedCopyWith<$Res> {
  __$AdopterAdoptionsLoadedCopyWithImpl(this._self, this._then);

  final _AdopterAdoptionsLoaded _self;
  final $Res Function(_AdopterAdoptionsLoaded) _then;

/// Create a copy of AdopterAdoptionsLoaded
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? hasMore = null,Object? status = null,}) {
  return _then(_AdopterAdoptionsLoaded(
entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<AdopterAdoptionRequest>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdopterAdoptionLoadStatus,
  ));
}


}

// dart format on
