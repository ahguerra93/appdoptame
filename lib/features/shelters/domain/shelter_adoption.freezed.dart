// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shelter_adoption.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShelterAdoption {

 String get id; String get petName; Uri? get coverPhotoUrl; DateTime? get coverPhotoExpiresAt; AdoptionStatus get status; String get applicantName; String? get applicantPhone; String? get applicantCity; DateTime? get reviewDueAt;
/// Create a copy of ShelterAdoption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelterAdoptionCopyWith<ShelterAdoption> get copyWith => _$ShelterAdoptionCopyWithImpl<ShelterAdoption>(this as ShelterAdoption, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShelterAdoption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelterAdoption&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.petName, _this.petName) || other.petName == _this.petName)&&(identical(other.coverPhotoUrl, _this.coverPhotoUrl) || other.coverPhotoUrl == _this.coverPhotoUrl)&&(identical(other.coverPhotoExpiresAt, _this.coverPhotoExpiresAt) || other.coverPhotoExpiresAt == _this.coverPhotoExpiresAt)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.applicantName, _this.applicantName) || other.applicantName == _this.applicantName)&&(identical(other.applicantPhone, _this.applicantPhone) || other.applicantPhone == _this.applicantPhone)&&(identical(other.applicantCity, _this.applicantCity) || other.applicantCity == _this.applicantCity)&&(identical(other.reviewDueAt, _this.reviewDueAt) || other.reviewDueAt == _this.reviewDueAt));
}


@override
int get hashCode {
  final _this = this as ShelterAdoption;
  return Object.hash(runtimeType,_this.id,_this.petName,_this.coverPhotoUrl,_this.coverPhotoExpiresAt,_this.status,_this.applicantName,_this.applicantPhone,_this.applicantCity,_this.reviewDueAt);
}



}

/// @nodoc
abstract mixin class $ShelterAdoptionCopyWith<$Res>  {
  factory $ShelterAdoptionCopyWith(ShelterAdoption value, $Res Function(ShelterAdoption) _then) = _$ShelterAdoptionCopyWithImpl;
@useResult
$Res call({
 String id, String petName, Uri? coverPhotoUrl, DateTime? coverPhotoExpiresAt, AdoptionStatus status, String applicantName, String? applicantPhone, String? applicantCity, DateTime? reviewDueAt
});




}
/// @nodoc
class _$ShelterAdoptionCopyWithImpl<$Res>
    implements $ShelterAdoptionCopyWith<$Res> {
  _$ShelterAdoptionCopyWithImpl(this._self, this._then);

  final ShelterAdoption _self;
  final $Res Function(ShelterAdoption) _then;

/// Create a copy of ShelterAdoption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? petName = null,Object? coverPhotoUrl = freezed,Object? coverPhotoExpiresAt = freezed,Object? status = null,Object? applicantName = null,Object? applicantPhone = freezed,Object? applicantCity = freezed,Object? reviewDueAt = freezed,}) {
  return _then(ShelterAdoption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,petName: null == petName ? _self.petName : petName // ignore: cast_nullable_to_non_nullable
as String,coverPhotoUrl: freezed == coverPhotoUrl ? _self.coverPhotoUrl : coverPhotoUrl // ignore: cast_nullable_to_non_nullable
as Uri?,coverPhotoExpiresAt: freezed == coverPhotoExpiresAt ? _self.coverPhotoExpiresAt : coverPhotoExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdoptionStatus,applicantName: null == applicantName ? _self.applicantName : applicantName // ignore: cast_nullable_to_non_nullable
as String,applicantPhone: freezed == applicantPhone ? _self.applicantPhone : applicantPhone // ignore: cast_nullable_to_non_nullable
as String?,applicantCity: freezed == applicantCity ? _self.applicantCity : applicantCity // ignore: cast_nullable_to_non_nullable
as String?,reviewDueAt: freezed == reviewDueAt ? _self.reviewDueAt : reviewDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShelterAdoption].
extension ShelterAdoptionPatterns on ShelterAdoption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelterAdoption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelterAdoption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelterAdoption value)  $default,){
final _that = this;
switch (_that) {
case _ShelterAdoption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelterAdoption value)?  $default,){
final _that = this;
switch (_that) {
case _ShelterAdoption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String petName,  Uri? coverPhotoUrl,  DateTime? coverPhotoExpiresAt,  AdoptionStatus status,  String applicantName,  String? applicantPhone,  String? applicantCity,  DateTime? reviewDueAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShelterAdoption() when $default != null:
return $default(_that.id,_that.petName,_that.coverPhotoUrl,_that.coverPhotoExpiresAt,_that.status,_that.applicantName,_that.applicantPhone,_that.applicantCity,_that.reviewDueAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String petName,  Uri? coverPhotoUrl,  DateTime? coverPhotoExpiresAt,  AdoptionStatus status,  String applicantName,  String? applicantPhone,  String? applicantCity,  DateTime? reviewDueAt)  $default,) {final _that = this;
switch (_that) {
case _ShelterAdoption():
return $default(_that.id,_that.petName,_that.coverPhotoUrl,_that.coverPhotoExpiresAt,_that.status,_that.applicantName,_that.applicantPhone,_that.applicantCity,_that.reviewDueAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String petName,  Uri? coverPhotoUrl,  DateTime? coverPhotoExpiresAt,  AdoptionStatus status,  String applicantName,  String? applicantPhone,  String? applicantCity,  DateTime? reviewDueAt)?  $default,) {final _that = this;
switch (_that) {
case _ShelterAdoption() when $default != null:
return $default(_that.id,_that.petName,_that.coverPhotoUrl,_that.coverPhotoExpiresAt,_that.status,_that.applicantName,_that.applicantPhone,_that.applicantCity,_that.reviewDueAt);case _:
  return null;

}
}

}

/// @nodoc


class _ShelterAdoption implements ShelterAdoption {
  const _ShelterAdoption({required this.id, required this.petName, this.coverPhotoUrl, this.coverPhotoExpiresAt, required this.status, required this.applicantName, this.applicantPhone, this.applicantCity, this.reviewDueAt});
  

@override final  String id;
@override final  String petName;
@override final  Uri? coverPhotoUrl;
@override final  DateTime? coverPhotoExpiresAt;
@override final  AdoptionStatus status;
@override final  String applicantName;
@override final  String? applicantPhone;
@override final  String? applicantCity;
@override final  DateTime? reviewDueAt;

/// Create a copy of ShelterAdoption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelterAdoptionCopyWith<_ShelterAdoption> get copyWith => __$ShelterAdoptionCopyWithImpl<_ShelterAdoption>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelterAdoption&&(identical(other.id, id) || other.id == id)&&(identical(other.petName, petName) || other.petName == petName)&&(identical(other.coverPhotoUrl, coverPhotoUrl) || other.coverPhotoUrl == coverPhotoUrl)&&(identical(other.coverPhotoExpiresAt, coverPhotoExpiresAt) || other.coverPhotoExpiresAt == coverPhotoExpiresAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.applicantName, applicantName) || other.applicantName == applicantName)&&(identical(other.applicantPhone, applicantPhone) || other.applicantPhone == applicantPhone)&&(identical(other.applicantCity, applicantCity) || other.applicantCity == applicantCity)&&(identical(other.reviewDueAt, reviewDueAt) || other.reviewDueAt == reviewDueAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,petName,coverPhotoUrl,coverPhotoExpiresAt,status,applicantName,applicantPhone,applicantCity,reviewDueAt);
}



}

/// @nodoc
abstract mixin class _$ShelterAdoptionCopyWith<$Res> implements $ShelterAdoptionCopyWith<$Res> {
  factory _$ShelterAdoptionCopyWith(_ShelterAdoption value, $Res Function(_ShelterAdoption) _then) = __$ShelterAdoptionCopyWithImpl;
@override @useResult
$Res call({
 String id, String petName, Uri? coverPhotoUrl, DateTime? coverPhotoExpiresAt, AdoptionStatus status, String applicantName, String? applicantPhone, String? applicantCity, DateTime? reviewDueAt
});




}
/// @nodoc
class __$ShelterAdoptionCopyWithImpl<$Res>
    implements _$ShelterAdoptionCopyWith<$Res> {
  __$ShelterAdoptionCopyWithImpl(this._self, this._then);

  final _ShelterAdoption _self;
  final $Res Function(_ShelterAdoption) _then;

/// Create a copy of ShelterAdoption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? petName = null,Object? coverPhotoUrl = freezed,Object? coverPhotoExpiresAt = freezed,Object? status = null,Object? applicantName = null,Object? applicantPhone = freezed,Object? applicantCity = freezed,Object? reviewDueAt = freezed,}) {
  return _then(_ShelterAdoption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,petName: null == petName ? _self.petName : petName // ignore: cast_nullable_to_non_nullable
as String,coverPhotoUrl: freezed == coverPhotoUrl ? _self.coverPhotoUrl : coverPhotoUrl // ignore: cast_nullable_to_non_nullable
as Uri?,coverPhotoExpiresAt: freezed == coverPhotoExpiresAt ? _self.coverPhotoExpiresAt : coverPhotoExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdoptionStatus,applicantName: null == applicantName ? _self.applicantName : applicantName // ignore: cast_nullable_to_non_nullable
as String,applicantPhone: freezed == applicantPhone ? _self.applicantPhone : applicantPhone // ignore: cast_nullable_to_non_nullable
as String?,applicantCity: freezed == applicantCity ? _self.applicantCity : applicantCity // ignore: cast_nullable_to_non_nullable
as String?,reviewDueAt: freezed == reviewDueAt ? _self.reviewDueAt : reviewDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
