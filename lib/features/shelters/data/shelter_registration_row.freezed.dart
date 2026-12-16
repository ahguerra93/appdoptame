// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shelter_registration_row.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShelterRegistrationRow {

 String get id; String get status; String get name; String get phone; String? get contactEmail; String get address; String get city; String? get department; String? get postalCode; String? get rejectionReason;
/// Create a copy of ShelterRegistrationRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelterRegistrationRowCopyWith<ShelterRegistrationRow> get copyWith => _$ShelterRegistrationRowCopyWithImpl<ShelterRegistrationRow>(this as ShelterRegistrationRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShelterRegistrationRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelterRegistrationRow&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.contactEmail, _this.contactEmail) || other.contactEmail == _this.contactEmail)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.department, _this.department) || other.department == _this.department)&&(identical(other.postalCode, _this.postalCode) || other.postalCode == _this.postalCode)&&(identical(other.rejectionReason, _this.rejectionReason) || other.rejectionReason == _this.rejectionReason));
}


@override
int get hashCode {
  final _this = this as ShelterRegistrationRow;
  return Object.hash(runtimeType,_this.id,_this.status,_this.name,_this.phone,_this.contactEmail,_this.address,_this.city,_this.department,_this.postalCode,_this.rejectionReason);
}

@override
String toString() {
  final _this = this as ShelterRegistrationRow;
  return 'ShelterRegistrationRow(id: ${_this.id}, status: ${_this.status}, name: ${_this.name}, phone: ${_this.phone}, contactEmail: ${_this.contactEmail}, address: ${_this.address}, city: ${_this.city}, department: ${_this.department}, postalCode: ${_this.postalCode}, rejectionReason: ${_this.rejectionReason})';
}


}

/// @nodoc
abstract mixin class $ShelterRegistrationRowCopyWith<$Res>  {
  factory $ShelterRegistrationRowCopyWith(ShelterRegistrationRow value, $Res Function(ShelterRegistrationRow) _then) = _$ShelterRegistrationRowCopyWithImpl;
@useResult
$Res call({
 String id, String status, String name, String phone, String? contactEmail, String address, String city, String? department, String? postalCode, String? rejectionReason
});




}
/// @nodoc
class _$ShelterRegistrationRowCopyWithImpl<$Res>
    implements $ShelterRegistrationRowCopyWith<$Res> {
  _$ShelterRegistrationRowCopyWithImpl(this._self, this._then);

  final ShelterRegistrationRow _self;
  final $Res Function(ShelterRegistrationRow) _then;

/// Create a copy of ShelterRegistrationRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? name = null,Object? phone = null,Object? contactEmail = freezed,Object? address = null,Object? city = null,Object? department = freezed,Object? postalCode = freezed,Object? rejectionReason = freezed,}) {
  return _then(ShelterRegistrationRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,department: freezed == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShelterRegistrationRow].
extension ShelterRegistrationRowPatterns on ShelterRegistrationRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelterRegistrationRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelterRegistrationRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelterRegistrationRow value)  $default,){
final _that = this;
switch (_that) {
case _ShelterRegistrationRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelterRegistrationRow value)?  $default,){
final _that = this;
switch (_that) {
case _ShelterRegistrationRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String status,  String name,  String phone,  String? contactEmail,  String address,  String city,  String? department,  String? postalCode,  String? rejectionReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShelterRegistrationRow() when $default != null:
return $default(_that.id,_that.status,_that.name,_that.phone,_that.contactEmail,_that.address,_that.city,_that.department,_that.postalCode,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String status,  String name,  String phone,  String? contactEmail,  String address,  String city,  String? department,  String? postalCode,  String? rejectionReason)  $default,) {final _that = this;
switch (_that) {
case _ShelterRegistrationRow():
return $default(_that.id,_that.status,_that.name,_that.phone,_that.contactEmail,_that.address,_that.city,_that.department,_that.postalCode,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String status,  String name,  String phone,  String? contactEmail,  String address,  String city,  String? department,  String? postalCode,  String? rejectionReason)?  $default,) {final _that = this;
switch (_that) {
case _ShelterRegistrationRow() when $default != null:
return $default(_that.id,_that.status,_that.name,_that.phone,_that.contactEmail,_that.address,_that.city,_that.department,_that.postalCode,_that.rejectionReason);case _:
  return null;

}
}

}

/// @nodoc


class _ShelterRegistrationRow extends ShelterRegistrationRow {
  const _ShelterRegistrationRow({required this.id, required this.status, required this.name, required this.phone, this.contactEmail, required this.address, required this.city, this.department, this.postalCode, this.rejectionReason}): super._();
  

@override final  String id;
@override final  String status;
@override final  String name;
@override final  String phone;
@override final  String? contactEmail;
@override final  String address;
@override final  String city;
@override final  String? department;
@override final  String? postalCode;
@override final  String? rejectionReason;

/// Create a copy of ShelterRegistrationRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelterRegistrationRowCopyWith<_ShelterRegistrationRow> get copyWith => __$ShelterRegistrationRowCopyWithImpl<_ShelterRegistrationRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelterRegistrationRow&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.department, department) || other.department == department)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,status,name,phone,contactEmail,address,city,department,postalCode,rejectionReason);
}

@override
String toString() {
    return 'ShelterRegistrationRow(id: $id, status: $status, name: $name, phone: $phone, contactEmail: $contactEmail, address: $address, city: $city, department: $department, postalCode: $postalCode, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class _$ShelterRegistrationRowCopyWith<$Res> implements $ShelterRegistrationRowCopyWith<$Res> {
  factory _$ShelterRegistrationRowCopyWith(_ShelterRegistrationRow value, $Res Function(_ShelterRegistrationRow) _then) = __$ShelterRegistrationRowCopyWithImpl;
@override @useResult
$Res call({
 String id, String status, String name, String phone, String? contactEmail, String address, String city, String? department, String? postalCode, String? rejectionReason
});




}
/// @nodoc
class __$ShelterRegistrationRowCopyWithImpl<$Res>
    implements _$ShelterRegistrationRowCopyWith<$Res> {
  __$ShelterRegistrationRowCopyWithImpl(this._self, this._then);

  final _ShelterRegistrationRow _self;
  final $Res Function(_ShelterRegistrationRow) _then;

/// Create a copy of ShelterRegistrationRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? name = null,Object? phone = null,Object? contactEmail = freezed,Object? address = null,Object? city = null,Object? department = freezed,Object? postalCode = freezed,Object? rejectionReason = freezed,}) {
  return _then(_ShelterRegistrationRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,department: freezed == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
