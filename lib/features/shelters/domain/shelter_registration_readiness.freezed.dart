// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shelter_registration_readiness.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShelterRegistrationReadiness {

 String? get shelterId; ShelterRegistrationStatus? get shelterStatus; bool get profileCompleted; bool get shelterDataCompleted; bool get shelterPhotosCompleted; bool get identityVerified; ShelterIdentityStatus? get identityStatus; bool get registrationComplete;
/// Create a copy of ShelterRegistrationReadiness
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelterRegistrationReadinessCopyWith<ShelterRegistrationReadiness> get copyWith => _$ShelterRegistrationReadinessCopyWithImpl<ShelterRegistrationReadiness>(this as ShelterRegistrationReadiness, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShelterRegistrationReadiness;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelterRegistrationReadiness&&(identical(other.shelterId, _this.shelterId) || other.shelterId == _this.shelterId)&&(identical(other.shelterStatus, _this.shelterStatus) || other.shelterStatus == _this.shelterStatus)&&(identical(other.profileCompleted, _this.profileCompleted) || other.profileCompleted == _this.profileCompleted)&&(identical(other.shelterDataCompleted, _this.shelterDataCompleted) || other.shelterDataCompleted == _this.shelterDataCompleted)&&(identical(other.shelterPhotosCompleted, _this.shelterPhotosCompleted) || other.shelterPhotosCompleted == _this.shelterPhotosCompleted)&&(identical(other.identityVerified, _this.identityVerified) || other.identityVerified == _this.identityVerified)&&(identical(other.identityStatus, _this.identityStatus) || other.identityStatus == _this.identityStatus)&&(identical(other.registrationComplete, _this.registrationComplete) || other.registrationComplete == _this.registrationComplete));
}


@override
int get hashCode {
  final _this = this as ShelterRegistrationReadiness;
  return Object.hash(runtimeType,_this.shelterId,_this.shelterStatus,_this.profileCompleted,_this.shelterDataCompleted,_this.shelterPhotosCompleted,_this.identityVerified,_this.identityStatus,_this.registrationComplete);
}

@override
String toString() {
  final _this = this as ShelterRegistrationReadiness;
  return 'ShelterRegistrationReadiness(shelterId: ${_this.shelterId}, shelterStatus: ${_this.shelterStatus}, profileCompleted: ${_this.profileCompleted}, shelterDataCompleted: ${_this.shelterDataCompleted}, shelterPhotosCompleted: ${_this.shelterPhotosCompleted}, identityVerified: ${_this.identityVerified}, identityStatus: ${_this.identityStatus}, registrationComplete: ${_this.registrationComplete})';
}


}

/// @nodoc
abstract mixin class $ShelterRegistrationReadinessCopyWith<$Res>  {
  factory $ShelterRegistrationReadinessCopyWith(ShelterRegistrationReadiness value, $Res Function(ShelterRegistrationReadiness) _then) = _$ShelterRegistrationReadinessCopyWithImpl;
@useResult
$Res call({
 String? shelterId, ShelterRegistrationStatus? shelterStatus, bool profileCompleted, bool shelterDataCompleted, bool shelterPhotosCompleted, bool identityVerified, ShelterIdentityStatus? identityStatus, bool registrationComplete
});




}
/// @nodoc
class _$ShelterRegistrationReadinessCopyWithImpl<$Res>
    implements $ShelterRegistrationReadinessCopyWith<$Res> {
  _$ShelterRegistrationReadinessCopyWithImpl(this._self, this._then);

  final ShelterRegistrationReadiness _self;
  final $Res Function(ShelterRegistrationReadiness) _then;

/// Create a copy of ShelterRegistrationReadiness
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? shelterId = freezed,Object? shelterStatus = freezed,Object? profileCompleted = null,Object? shelterDataCompleted = null,Object? shelterPhotosCompleted = null,Object? identityVerified = null,Object? identityStatus = freezed,Object? registrationComplete = null,}) {
  return _then(ShelterRegistrationReadiness(
shelterId: freezed == shelterId ? _self.shelterId : shelterId // ignore: cast_nullable_to_non_nullable
as String?,shelterStatus: freezed == shelterStatus ? _self.shelterStatus : shelterStatus // ignore: cast_nullable_to_non_nullable
as ShelterRegistrationStatus?,profileCompleted: null == profileCompleted ? _self.profileCompleted : profileCompleted // ignore: cast_nullable_to_non_nullable
as bool,shelterDataCompleted: null == shelterDataCompleted ? _self.shelterDataCompleted : shelterDataCompleted // ignore: cast_nullable_to_non_nullable
as bool,shelterPhotosCompleted: null == shelterPhotosCompleted ? _self.shelterPhotosCompleted : shelterPhotosCompleted // ignore: cast_nullable_to_non_nullable
as bool,identityVerified: null == identityVerified ? _self.identityVerified : identityVerified // ignore: cast_nullable_to_non_nullable
as bool,identityStatus: freezed == identityStatus ? _self.identityStatus : identityStatus // ignore: cast_nullable_to_non_nullable
as ShelterIdentityStatus?,registrationComplete: null == registrationComplete ? _self.registrationComplete : registrationComplete // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ShelterRegistrationReadiness].
extension ShelterRegistrationReadinessPatterns on ShelterRegistrationReadiness {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelterRegistrationReadiness value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelterRegistrationReadiness() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelterRegistrationReadiness value)  $default,){
final _that = this;
switch (_that) {
case _ShelterRegistrationReadiness():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelterRegistrationReadiness value)?  $default,){
final _that = this;
switch (_that) {
case _ShelterRegistrationReadiness() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? shelterId,  ShelterRegistrationStatus? shelterStatus,  bool profileCompleted,  bool shelterDataCompleted,  bool shelterPhotosCompleted,  bool identityVerified,  ShelterIdentityStatus? identityStatus,  bool registrationComplete)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShelterRegistrationReadiness() when $default != null:
return $default(_that.shelterId,_that.shelterStatus,_that.profileCompleted,_that.shelterDataCompleted,_that.shelterPhotosCompleted,_that.identityVerified,_that.identityStatus,_that.registrationComplete);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? shelterId,  ShelterRegistrationStatus? shelterStatus,  bool profileCompleted,  bool shelterDataCompleted,  bool shelterPhotosCompleted,  bool identityVerified,  ShelterIdentityStatus? identityStatus,  bool registrationComplete)  $default,) {final _that = this;
switch (_that) {
case _ShelterRegistrationReadiness():
return $default(_that.shelterId,_that.shelterStatus,_that.profileCompleted,_that.shelterDataCompleted,_that.shelterPhotosCompleted,_that.identityVerified,_that.identityStatus,_that.registrationComplete);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? shelterId,  ShelterRegistrationStatus? shelterStatus,  bool profileCompleted,  bool shelterDataCompleted,  bool shelterPhotosCompleted,  bool identityVerified,  ShelterIdentityStatus? identityStatus,  bool registrationComplete)?  $default,) {final _that = this;
switch (_that) {
case _ShelterRegistrationReadiness() when $default != null:
return $default(_that.shelterId,_that.shelterStatus,_that.profileCompleted,_that.shelterDataCompleted,_that.shelterPhotosCompleted,_that.identityVerified,_that.identityStatus,_that.registrationComplete);case _:
  return null;

}
}

}

/// @nodoc


class _ShelterRegistrationReadiness implements ShelterRegistrationReadiness {
  const _ShelterRegistrationReadiness({required this.shelterId, required this.shelterStatus, required this.profileCompleted, required this.shelterDataCompleted, required this.shelterPhotosCompleted, required this.identityVerified, this.identityStatus, required this.registrationComplete});
  

@override final  String? shelterId;
@override final  ShelterRegistrationStatus? shelterStatus;
@override final  bool profileCompleted;
@override final  bool shelterDataCompleted;
@override final  bool shelterPhotosCompleted;
@override final  bool identityVerified;
@override final  ShelterIdentityStatus? identityStatus;
@override final  bool registrationComplete;

/// Create a copy of ShelterRegistrationReadiness
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelterRegistrationReadinessCopyWith<_ShelterRegistrationReadiness> get copyWith => __$ShelterRegistrationReadinessCopyWithImpl<_ShelterRegistrationReadiness>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelterRegistrationReadiness&&(identical(other.shelterId, shelterId) || other.shelterId == shelterId)&&(identical(other.shelterStatus, shelterStatus) || other.shelterStatus == shelterStatus)&&(identical(other.profileCompleted, profileCompleted) || other.profileCompleted == profileCompleted)&&(identical(other.shelterDataCompleted, shelterDataCompleted) || other.shelterDataCompleted == shelterDataCompleted)&&(identical(other.shelterPhotosCompleted, shelterPhotosCompleted) || other.shelterPhotosCompleted == shelterPhotosCompleted)&&(identical(other.identityVerified, identityVerified) || other.identityVerified == identityVerified)&&(identical(other.identityStatus, identityStatus) || other.identityStatus == identityStatus)&&(identical(other.registrationComplete, registrationComplete) || other.registrationComplete == registrationComplete));
}


@override
int get hashCode {
    return Object.hash(runtimeType,shelterId,shelterStatus,profileCompleted,shelterDataCompleted,shelterPhotosCompleted,identityVerified,identityStatus,registrationComplete);
}

@override
String toString() {
    return 'ShelterRegistrationReadiness(shelterId: $shelterId, shelterStatus: $shelterStatus, profileCompleted: $profileCompleted, shelterDataCompleted: $shelterDataCompleted, shelterPhotosCompleted: $shelterPhotosCompleted, identityVerified: $identityVerified, identityStatus: $identityStatus, registrationComplete: $registrationComplete)';
}


}

/// @nodoc
abstract mixin class _$ShelterRegistrationReadinessCopyWith<$Res> implements $ShelterRegistrationReadinessCopyWith<$Res> {
  factory _$ShelterRegistrationReadinessCopyWith(_ShelterRegistrationReadiness value, $Res Function(_ShelterRegistrationReadiness) _then) = __$ShelterRegistrationReadinessCopyWithImpl;
@override @useResult
$Res call({
 String? shelterId, ShelterRegistrationStatus? shelterStatus, bool profileCompleted, bool shelterDataCompleted, bool shelterPhotosCompleted, bool identityVerified, ShelterIdentityStatus? identityStatus, bool registrationComplete
});




}
/// @nodoc
class __$ShelterRegistrationReadinessCopyWithImpl<$Res>
    implements _$ShelterRegistrationReadinessCopyWith<$Res> {
  __$ShelterRegistrationReadinessCopyWithImpl(this._self, this._then);

  final _ShelterRegistrationReadiness _self;
  final $Res Function(_ShelterRegistrationReadiness) _then;

/// Create a copy of ShelterRegistrationReadiness
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? shelterId = freezed,Object? shelterStatus = freezed,Object? profileCompleted = null,Object? shelterDataCompleted = null,Object? shelterPhotosCompleted = null,Object? identityVerified = null,Object? identityStatus = freezed,Object? registrationComplete = null,}) {
  return _then(_ShelterRegistrationReadiness(
shelterId: freezed == shelterId ? _self.shelterId : shelterId // ignore: cast_nullable_to_non_nullable
as String?,shelterStatus: freezed == shelterStatus ? _self.shelterStatus : shelterStatus // ignore: cast_nullable_to_non_nullable
as ShelterRegistrationStatus?,profileCompleted: null == profileCompleted ? _self.profileCompleted : profileCompleted // ignore: cast_nullable_to_non_nullable
as bool,shelterDataCompleted: null == shelterDataCompleted ? _self.shelterDataCompleted : shelterDataCompleted // ignore: cast_nullable_to_non_nullable
as bool,shelterPhotosCompleted: null == shelterPhotosCompleted ? _self.shelterPhotosCompleted : shelterPhotosCompleted // ignore: cast_nullable_to_non_nullable
as bool,identityVerified: null == identityVerified ? _self.identityVerified : identityVerified // ignore: cast_nullable_to_non_nullable
as bool,identityStatus: freezed == identityStatus ? _self.identityStatus : identityStatus // ignore: cast_nullable_to_non_nullable
as ShelterIdentityStatus?,registrationComplete: null == registrationComplete ? _self.registrationComplete : registrationComplete // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
