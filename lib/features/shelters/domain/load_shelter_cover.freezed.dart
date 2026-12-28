// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'load_shelter_cover.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShelterCover {

 Uri get url; DateTime get expiresAt;
/// Create a copy of ShelterCover
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelterCoverCopyWith<ShelterCover> get copyWith => _$ShelterCoverCopyWithImpl<ShelterCover>(this as ShelterCover, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShelterCover;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelterCover&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}


@override
int get hashCode {
  final _this = this as ShelterCover;
  return Object.hash(runtimeType,_this.url,_this.expiresAt);
}

@override
String toString() {
  final _this = this as ShelterCover;
  return 'ShelterCover(url: ${_this.url}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $ShelterCoverCopyWith<$Res>  {
  factory $ShelterCoverCopyWith(ShelterCover value, $Res Function(ShelterCover) _then) = _$ShelterCoverCopyWithImpl;
@useResult
$Res call({
 Uri url, DateTime expiresAt
});




}
/// @nodoc
class _$ShelterCoverCopyWithImpl<$Res>
    implements $ShelterCoverCopyWith<$Res> {
  _$ShelterCoverCopyWithImpl(this._self, this._then);

  final ShelterCover _self;
  final $Res Function(ShelterCover) _then;

/// Create a copy of ShelterCover
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? expiresAt = null,}) {
  return _then(ShelterCover(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ShelterCover].
extension ShelterCoverPatterns on ShelterCover {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelterCover value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelterCover() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelterCover value)  $default,){
final _that = this;
switch (_that) {
case _ShelterCover():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelterCover value)?  $default,){
final _that = this;
switch (_that) {
case _ShelterCover() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Uri url,  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShelterCover() when $default != null:
return $default(_that.url,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Uri url,  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _ShelterCover():
return $default(_that.url,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Uri url,  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _ShelterCover() when $default != null:
return $default(_that.url,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc


class _ShelterCover implements ShelterCover {
  const _ShelterCover({required this.url, required this.expiresAt});
  

@override final  Uri url;
@override final  DateTime expiresAt;

/// Create a copy of ShelterCover
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelterCoverCopyWith<_ShelterCover> get copyWith => __$ShelterCoverCopyWithImpl<_ShelterCover>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelterCover&&(identical(other.url, url) || other.url == url)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url,expiresAt);
}

@override
String toString() {
    return 'ShelterCover(url: $url, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$ShelterCoverCopyWith<$Res> implements $ShelterCoverCopyWith<$Res> {
  factory _$ShelterCoverCopyWith(_ShelterCover value, $Res Function(_ShelterCover) _then) = __$ShelterCoverCopyWithImpl;
@override @useResult
$Res call({
 Uri url, DateTime expiresAt
});




}
/// @nodoc
class __$ShelterCoverCopyWithImpl<$Res>
    implements _$ShelterCoverCopyWith<$Res> {
  __$ShelterCoverCopyWithImpl(this._self, this._then);

  final _ShelterCover _self;
  final $Res Function(_ShelterCover) _then;

/// Create a copy of ShelterCover
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? expiresAt = null,}) {
  return _then(_ShelterCover(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
