// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'adoption_request_readiness_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdoptionRequestReadinessResponse {

 bool get profileCompleted; bool get identitySubmitted; bool get identityVerified; String? get requestId; String? get requestStatus; String? get identityStatus; String? get identityRejectionReason;
/// Create a copy of AdoptionRequestReadinessResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdoptionRequestReadinessResponseCopyWith<AdoptionRequestReadinessResponse> get copyWith => _$AdoptionRequestReadinessResponseCopyWithImpl<AdoptionRequestReadinessResponse>(this as AdoptionRequestReadinessResponse, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdoptionRequestReadinessResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdoptionRequestReadinessResponse&&(identical(other.profileCompleted, _this.profileCompleted) || other.profileCompleted == _this.profileCompleted)&&(identical(other.identitySubmitted, _this.identitySubmitted) || other.identitySubmitted == _this.identitySubmitted)&&(identical(other.identityVerified, _this.identityVerified) || other.identityVerified == _this.identityVerified)&&(identical(other.requestId, _this.requestId) || other.requestId == _this.requestId)&&(identical(other.requestStatus, _this.requestStatus) || other.requestStatus == _this.requestStatus)&&(identical(other.identityStatus, _this.identityStatus) || other.identityStatus == _this.identityStatus)&&(identical(other.identityRejectionReason, _this.identityRejectionReason) || other.identityRejectionReason == _this.identityRejectionReason));
}


@override
int get hashCode {
  final _this = this as AdoptionRequestReadinessResponse;
  return Object.hash(runtimeType,_this.profileCompleted,_this.identitySubmitted,_this.identityVerified,_this.requestId,_this.requestStatus,_this.identityStatus,_this.identityRejectionReason);
}

@override
String toString() {
  final _this = this as AdoptionRequestReadinessResponse;
  return 'AdoptionRequestReadinessResponse(profileCompleted: ${_this.profileCompleted}, identitySubmitted: ${_this.identitySubmitted}, identityVerified: ${_this.identityVerified}, requestId: ${_this.requestId}, requestStatus: ${_this.requestStatus}, identityStatus: ${_this.identityStatus}, identityRejectionReason: ${_this.identityRejectionReason})';
}


}

/// @nodoc
abstract mixin class $AdoptionRequestReadinessResponseCopyWith<$Res>  {
  factory $AdoptionRequestReadinessResponseCopyWith(AdoptionRequestReadinessResponse value, $Res Function(AdoptionRequestReadinessResponse) _then) = _$AdoptionRequestReadinessResponseCopyWithImpl;
@useResult
$Res call({
 bool profileCompleted, bool identitySubmitted, bool identityVerified, String? requestId, String? requestStatus, String? identityStatus, String? identityRejectionReason
});




}
/// @nodoc
class _$AdoptionRequestReadinessResponseCopyWithImpl<$Res>
    implements $AdoptionRequestReadinessResponseCopyWith<$Res> {
  _$AdoptionRequestReadinessResponseCopyWithImpl(this._self, this._then);

  final AdoptionRequestReadinessResponse _self;
  final $Res Function(AdoptionRequestReadinessResponse) _then;

/// Create a copy of AdoptionRequestReadinessResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profileCompleted = null,Object? identitySubmitted = null,Object? identityVerified = null,Object? requestId = freezed,Object? requestStatus = freezed,Object? identityStatus = freezed,Object? identityRejectionReason = freezed,}) {
  return _then(AdoptionRequestReadinessResponse(
profileCompleted: null == profileCompleted ? _self.profileCompleted : profileCompleted // ignore: cast_nullable_to_non_nullable
as bool,identitySubmitted: null == identitySubmitted ? _self.identitySubmitted : identitySubmitted // ignore: cast_nullable_to_non_nullable
as bool,identityVerified: null == identityVerified ? _self.identityVerified : identityVerified // ignore: cast_nullable_to_non_nullable
as bool,requestId: freezed == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String?,requestStatus: freezed == requestStatus ? _self.requestStatus : requestStatus // ignore: cast_nullable_to_non_nullable
as String?,identityStatus: freezed == identityStatus ? _self.identityStatus : identityStatus // ignore: cast_nullable_to_non_nullable
as String?,identityRejectionReason: freezed == identityRejectionReason ? _self.identityRejectionReason : identityRejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdoptionRequestReadinessResponse].
extension AdoptionRequestReadinessResponsePatterns on AdoptionRequestReadinessResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdoptionRequestReadinessResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdoptionRequestReadinessResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdoptionRequestReadinessResponse value)  $default,){
final _that = this;
switch (_that) {
case _AdoptionRequestReadinessResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdoptionRequestReadinessResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AdoptionRequestReadinessResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool profileCompleted,  bool identitySubmitted,  bool identityVerified,  String? requestId,  String? requestStatus,  String? identityStatus,  String? identityRejectionReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdoptionRequestReadinessResponse() when $default != null:
return $default(_that.profileCompleted,_that.identitySubmitted,_that.identityVerified,_that.requestId,_that.requestStatus,_that.identityStatus,_that.identityRejectionReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool profileCompleted,  bool identitySubmitted,  bool identityVerified,  String? requestId,  String? requestStatus,  String? identityStatus,  String? identityRejectionReason)  $default,) {final _that = this;
switch (_that) {
case _AdoptionRequestReadinessResponse():
return $default(_that.profileCompleted,_that.identitySubmitted,_that.identityVerified,_that.requestId,_that.requestStatus,_that.identityStatus,_that.identityRejectionReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool profileCompleted,  bool identitySubmitted,  bool identityVerified,  String? requestId,  String? requestStatus,  String? identityStatus,  String? identityRejectionReason)?  $default,) {final _that = this;
switch (_that) {
case _AdoptionRequestReadinessResponse() when $default != null:
return $default(_that.profileCompleted,_that.identitySubmitted,_that.identityVerified,_that.requestId,_that.requestStatus,_that.identityStatus,_that.identityRejectionReason);case _:
  return null;

}
}

}

/// @nodoc


class _AdoptionRequestReadinessResponse extends AdoptionRequestReadinessResponse {
  const _AdoptionRequestReadinessResponse({required this.profileCompleted, required this.identitySubmitted, required this.identityVerified, required this.requestId, required this.requestStatus, required this.identityStatus, required this.identityRejectionReason}): super._();
  

@override final  bool profileCompleted;
@override final  bool identitySubmitted;
@override final  bool identityVerified;
@override final  String? requestId;
@override final  String? requestStatus;
@override final  String? identityStatus;
@override final  String? identityRejectionReason;

/// Create a copy of AdoptionRequestReadinessResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdoptionRequestReadinessResponseCopyWith<_AdoptionRequestReadinessResponse> get copyWith => __$AdoptionRequestReadinessResponseCopyWithImpl<_AdoptionRequestReadinessResponse>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdoptionRequestReadinessResponse&&(identical(other.profileCompleted, profileCompleted) || other.profileCompleted == profileCompleted)&&(identical(other.identitySubmitted, identitySubmitted) || other.identitySubmitted == identitySubmitted)&&(identical(other.identityVerified, identityVerified) || other.identityVerified == identityVerified)&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.requestStatus, requestStatus) || other.requestStatus == requestStatus)&&(identical(other.identityStatus, identityStatus) || other.identityStatus == identityStatus)&&(identical(other.identityRejectionReason, identityRejectionReason) || other.identityRejectionReason == identityRejectionReason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,profileCompleted,identitySubmitted,identityVerified,requestId,requestStatus,identityStatus,identityRejectionReason);
}

@override
String toString() {
    return 'AdoptionRequestReadinessResponse(profileCompleted: $profileCompleted, identitySubmitted: $identitySubmitted, identityVerified: $identityVerified, requestId: $requestId, requestStatus: $requestStatus, identityStatus: $identityStatus, identityRejectionReason: $identityRejectionReason)';
}


}

/// @nodoc
abstract mixin class _$AdoptionRequestReadinessResponseCopyWith<$Res> implements $AdoptionRequestReadinessResponseCopyWith<$Res> {
  factory _$AdoptionRequestReadinessResponseCopyWith(_AdoptionRequestReadinessResponse value, $Res Function(_AdoptionRequestReadinessResponse) _then) = __$AdoptionRequestReadinessResponseCopyWithImpl;
@override @useResult
$Res call({
 bool profileCompleted, bool identitySubmitted, bool identityVerified, String? requestId, String? requestStatus, String? identityStatus, String? identityRejectionReason
});




}
/// @nodoc
class __$AdoptionRequestReadinessResponseCopyWithImpl<$Res>
    implements _$AdoptionRequestReadinessResponseCopyWith<$Res> {
  __$AdoptionRequestReadinessResponseCopyWithImpl(this._self, this._then);

  final _AdoptionRequestReadinessResponse _self;
  final $Res Function(_AdoptionRequestReadinessResponse) _then;

/// Create a copy of AdoptionRequestReadinessResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profileCompleted = null,Object? identitySubmitted = null,Object? identityVerified = null,Object? requestId = freezed,Object? requestStatus = freezed,Object? identityStatus = freezed,Object? identityRejectionReason = freezed,}) {
  return _then(_AdoptionRequestReadinessResponse(
profileCompleted: null == profileCompleted ? _self.profileCompleted : profileCompleted // ignore: cast_nullable_to_non_nullable
as bool,identitySubmitted: null == identitySubmitted ? _self.identitySubmitted : identitySubmitted // ignore: cast_nullable_to_non_nullable
as bool,identityVerified: null == identityVerified ? _self.identityVerified : identityVerified // ignore: cast_nullable_to_non_nullable
as bool,requestId: freezed == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String?,requestStatus: freezed == requestStatus ? _self.requestStatus : requestStatus // ignore: cast_nullable_to_non_nullable
as String?,identityStatus: freezed == identityStatus ? _self.identityStatus : identityStatus // ignore: cast_nullable_to_non_nullable
as String?,identityRejectionReason: freezed == identityRejectionReason ? _self.identityRejectionReason : identityRejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
