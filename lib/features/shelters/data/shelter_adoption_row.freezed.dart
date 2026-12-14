// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shelter_adoption_row.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShelterAdoptionRow {

 String get requestId; String get petId; ShelterAdoptionStatus get status; String get applicantName; String? get applicantPhone; String? get applicantCity; DateTime? get reviewDueAt;
/// Create a copy of ShelterAdoptionRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelterAdoptionRowCopyWith<ShelterAdoptionRow> get copyWith => _$ShelterAdoptionRowCopyWithImpl<ShelterAdoptionRow>(this as ShelterAdoptionRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShelterAdoptionRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelterAdoptionRow&&(identical(other.requestId, _this.requestId) || other.requestId == _this.requestId)&&(identical(other.petId, _this.petId) || other.petId == _this.petId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.applicantName, _this.applicantName) || other.applicantName == _this.applicantName)&&(identical(other.applicantPhone, _this.applicantPhone) || other.applicantPhone == _this.applicantPhone)&&(identical(other.applicantCity, _this.applicantCity) || other.applicantCity == _this.applicantCity)&&(identical(other.reviewDueAt, _this.reviewDueAt) || other.reviewDueAt == _this.reviewDueAt));
}


@override
int get hashCode {
  final _this = this as ShelterAdoptionRow;
  return Object.hash(runtimeType,_this.requestId,_this.petId,_this.status,_this.applicantName,_this.applicantPhone,_this.applicantCity,_this.reviewDueAt);
}



}

/// @nodoc
abstract mixin class $ShelterAdoptionRowCopyWith<$Res>  {
  factory $ShelterAdoptionRowCopyWith(ShelterAdoptionRow value, $Res Function(ShelterAdoptionRow) _then) = _$ShelterAdoptionRowCopyWithImpl;
@useResult
$Res call({
 String requestId, String petId, ShelterAdoptionStatus status, String applicantName, String? applicantPhone, String? applicantCity, DateTime? reviewDueAt
});




}
/// @nodoc
class _$ShelterAdoptionRowCopyWithImpl<$Res>
    implements $ShelterAdoptionRowCopyWith<$Res> {
  _$ShelterAdoptionRowCopyWithImpl(this._self, this._then);

  final ShelterAdoptionRow _self;
  final $Res Function(ShelterAdoptionRow) _then;

/// Create a copy of ShelterAdoptionRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestId = null,Object? petId = null,Object? status = null,Object? applicantName = null,Object? applicantPhone = freezed,Object? applicantCity = freezed,Object? reviewDueAt = freezed,}) {
  return _then(ShelterAdoptionRow(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShelterAdoptionStatus,applicantName: null == applicantName ? _self.applicantName : applicantName // ignore: cast_nullable_to_non_nullable
as String,applicantPhone: freezed == applicantPhone ? _self.applicantPhone : applicantPhone // ignore: cast_nullable_to_non_nullable
as String?,applicantCity: freezed == applicantCity ? _self.applicantCity : applicantCity // ignore: cast_nullable_to_non_nullable
as String?,reviewDueAt: freezed == reviewDueAt ? _self.reviewDueAt : reviewDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShelterAdoptionRow].
extension ShelterAdoptionRowPatterns on ShelterAdoptionRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelterAdoptionRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelterAdoptionRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelterAdoptionRow value)  $default,){
final _that = this;
switch (_that) {
case _ShelterAdoptionRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelterAdoptionRow value)?  $default,){
final _that = this;
switch (_that) {
case _ShelterAdoptionRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String requestId,  String petId,  ShelterAdoptionStatus status,  String applicantName,  String? applicantPhone,  String? applicantCity,  DateTime? reviewDueAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShelterAdoptionRow() when $default != null:
return $default(_that.requestId,_that.petId,_that.status,_that.applicantName,_that.applicantPhone,_that.applicantCity,_that.reviewDueAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String requestId,  String petId,  ShelterAdoptionStatus status,  String applicantName,  String? applicantPhone,  String? applicantCity,  DateTime? reviewDueAt)  $default,) {final _that = this;
switch (_that) {
case _ShelterAdoptionRow():
return $default(_that.requestId,_that.petId,_that.status,_that.applicantName,_that.applicantPhone,_that.applicantCity,_that.reviewDueAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String requestId,  String petId,  ShelterAdoptionStatus status,  String applicantName,  String? applicantPhone,  String? applicantCity,  DateTime? reviewDueAt)?  $default,) {final _that = this;
switch (_that) {
case _ShelterAdoptionRow() when $default != null:
return $default(_that.requestId,_that.petId,_that.status,_that.applicantName,_that.applicantPhone,_that.applicantCity,_that.reviewDueAt);case _:
  return null;

}
}

}

/// @nodoc


class _ShelterAdoptionRow extends ShelterAdoptionRow {
  const _ShelterAdoptionRow({required this.requestId, required this.petId, required this.status, required this.applicantName, this.applicantPhone, this.applicantCity, this.reviewDueAt}): super._();
  

@override final  String requestId;
@override final  String petId;
@override final  ShelterAdoptionStatus status;
@override final  String applicantName;
@override final  String? applicantPhone;
@override final  String? applicantCity;
@override final  DateTime? reviewDueAt;

/// Create a copy of ShelterAdoptionRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelterAdoptionRowCopyWith<_ShelterAdoptionRow> get copyWith => __$ShelterAdoptionRowCopyWithImpl<_ShelterAdoptionRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelterAdoptionRow&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.petId, petId) || other.petId == petId)&&(identical(other.status, status) || other.status == status)&&(identical(other.applicantName, applicantName) || other.applicantName == applicantName)&&(identical(other.applicantPhone, applicantPhone) || other.applicantPhone == applicantPhone)&&(identical(other.applicantCity, applicantCity) || other.applicantCity == applicantCity)&&(identical(other.reviewDueAt, reviewDueAt) || other.reviewDueAt == reviewDueAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requestId,petId,status,applicantName,applicantPhone,applicantCity,reviewDueAt);
}



}

/// @nodoc
abstract mixin class _$ShelterAdoptionRowCopyWith<$Res> implements $ShelterAdoptionRowCopyWith<$Res> {
  factory _$ShelterAdoptionRowCopyWith(_ShelterAdoptionRow value, $Res Function(_ShelterAdoptionRow) _then) = __$ShelterAdoptionRowCopyWithImpl;
@override @useResult
$Res call({
 String requestId, String petId, ShelterAdoptionStatus status, String applicantName, String? applicantPhone, String? applicantCity, DateTime? reviewDueAt
});




}
/// @nodoc
class __$ShelterAdoptionRowCopyWithImpl<$Res>
    implements _$ShelterAdoptionRowCopyWith<$Res> {
  __$ShelterAdoptionRowCopyWithImpl(this._self, this._then);

  final _ShelterAdoptionRow _self;
  final $Res Function(_ShelterAdoptionRow) _then;

/// Create a copy of ShelterAdoptionRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requestId = null,Object? petId = null,Object? status = null,Object? applicantName = null,Object? applicantPhone = freezed,Object? applicantCity = freezed,Object? reviewDueAt = freezed,}) {
  return _then(_ShelterAdoptionRow(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShelterAdoptionStatus,applicantName: null == applicantName ? _self.applicantName : applicantName // ignore: cast_nullable_to_non_nullable
as String,applicantPhone: freezed == applicantPhone ? _self.applicantPhone : applicantPhone // ignore: cast_nullable_to_non_nullable
as String?,applicantCity: freezed == applicantCity ? _self.applicantCity : applicantCity // ignore: cast_nullable_to_non_nullable
as String?,reviewDueAt: freezed == reviewDueAt ? _self.reviewDueAt : reviewDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
