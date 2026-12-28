// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account_access.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AccountAccess {

 Set<AccountPermission> get permissions; String? get incompleteShelterId;
/// Create a copy of AccountAccess
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountAccessCopyWith<AccountAccess> get copyWith => _$AccountAccessCopyWithImpl<AccountAccess>(this as AccountAccess, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccountAccess;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountAccess&&const DeepCollectionEquality().equals(other.permissions, _this.permissions)&&(identical(other.incompleteShelterId, _this.incompleteShelterId) || other.incompleteShelterId == _this.incompleteShelterId));
}


@override
int get hashCode {
  final _this = this as AccountAccess;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.permissions),_this.incompleteShelterId);
}

@override
String toString() {
  final _this = this as AccountAccess;
  return 'AccountAccess(permissions: ${_this.permissions}, incompleteShelterId: ${_this.incompleteShelterId})';
}


}

/// @nodoc
abstract mixin class $AccountAccessCopyWith<$Res>  {
  factory $AccountAccessCopyWith(AccountAccess value, $Res Function(AccountAccess) _then) = _$AccountAccessCopyWithImpl;
@useResult
$Res call({
 Set<AccountPermission> permissions, String? incompleteShelterId
});




}
/// @nodoc
class _$AccountAccessCopyWithImpl<$Res>
    implements $AccountAccessCopyWith<$Res> {
  _$AccountAccessCopyWithImpl(this._self, this._then);

  final AccountAccess _self;
  final $Res Function(AccountAccess) _then;

/// Create a copy of AccountAccess
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? permissions = null,Object? incompleteShelterId = freezed,}) {
  return _then(AccountAccess(
permissions: null == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as Set<AccountPermission>,incompleteShelterId: freezed == incompleteShelterId ? _self.incompleteShelterId : incompleteShelterId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AccountAccess].
extension AccountAccessPatterns on AccountAccess {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountAccess value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountAccess() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountAccess value)  $default,){
final _that = this;
switch (_that) {
case _AccountAccess():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountAccess value)?  $default,){
final _that = this;
switch (_that) {
case _AccountAccess() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Set<AccountPermission> permissions,  String? incompleteShelterId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountAccess() when $default != null:
return $default(_that.permissions,_that.incompleteShelterId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Set<AccountPermission> permissions,  String? incompleteShelterId)  $default,) {final _that = this;
switch (_that) {
case _AccountAccess():
return $default(_that.permissions,_that.incompleteShelterId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Set<AccountPermission> permissions,  String? incompleteShelterId)?  $default,) {final _that = this;
switch (_that) {
case _AccountAccess() when $default != null:
return $default(_that.permissions,_that.incompleteShelterId);case _:
  return null;

}
}

}

/// @nodoc


class _AccountAccess extends AccountAccess {
  const _AccountAccess({required  Set<AccountPermission> permissions, this.incompleteShelterId}): _permissions = permissions,super._();
  

 final  Set<AccountPermission> _permissions;
@override Set<AccountPermission> get permissions {
  if (_permissions is EqualUnmodifiableSetView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_permissions);
}

@override final  String? incompleteShelterId;

/// Create a copy of AccountAccess
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountAccessCopyWith<_AccountAccess> get copyWith => __$AccountAccessCopyWithImpl<_AccountAccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountAccess&&const DeepCollectionEquality().equals(other.permissions, _permissions)&&(identical(other.incompleteShelterId, incompleteShelterId) || other.incompleteShelterId == incompleteShelterId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_permissions),incompleteShelterId);
}

@override
String toString() {
    return 'AccountAccess(permissions: $permissions, incompleteShelterId: $incompleteShelterId)';
}


}

/// @nodoc
abstract mixin class _$AccountAccessCopyWith<$Res> implements $AccountAccessCopyWith<$Res> {
  factory _$AccountAccessCopyWith(_AccountAccess value, $Res Function(_AccountAccess) _then) = __$AccountAccessCopyWithImpl;
@override @useResult
$Res call({
 Set<AccountPermission> permissions, String? incompleteShelterId
});




}
/// @nodoc
class __$AccountAccessCopyWithImpl<$Res>
    implements _$AccountAccessCopyWith<$Res> {
  __$AccountAccessCopyWithImpl(this._self, this._then);

  final _AccountAccess _self;
  final $Res Function(_AccountAccess) _then;

/// Create a copy of AccountAccess
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? permissions = null,Object? incompleteShelterId = freezed,}) {
  return _then(_AccountAccess(
permissions: null == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as Set<AccountPermission>,incompleteShelterId: freezed == incompleteShelterId ? _self.incompleteShelterId : incompleteShelterId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
