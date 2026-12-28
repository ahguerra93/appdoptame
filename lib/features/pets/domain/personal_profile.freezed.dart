// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'personal_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PersonalProfile {

 String? get firstName; String? get firstSurname; String? get secondSurname; String? get phone; DateTime? get birthDate; String? get address; String? get city; BolivianDepartment? get department;
/// Create a copy of PersonalProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonalProfileCopyWith<PersonalProfile> get copyWith => _$PersonalProfileCopyWithImpl<PersonalProfile>(this as PersonalProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PersonalProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonalProfile&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.firstSurname, _this.firstSurname) || other.firstSurname == _this.firstSurname)&&(identical(other.secondSurname, _this.secondSurname) || other.secondSurname == _this.secondSurname)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.department, _this.department) || other.department == _this.department));
}


@override
int get hashCode {
  final _this = this as PersonalProfile;
  return Object.hash(runtimeType,_this.firstName,_this.firstSurname,_this.secondSurname,_this.phone,_this.birthDate,_this.address,_this.city,_this.department);
}

@override
String toString() {
  final _this = this as PersonalProfile;
  return 'PersonalProfile(firstName: ${_this.firstName}, firstSurname: ${_this.firstSurname}, secondSurname: ${_this.secondSurname}, phone: ${_this.phone}, birthDate: ${_this.birthDate}, address: ${_this.address}, city: ${_this.city}, department: ${_this.department})';
}


}

/// @nodoc
abstract mixin class $PersonalProfileCopyWith<$Res>  {
  factory $PersonalProfileCopyWith(PersonalProfile value, $Res Function(PersonalProfile) _then) = _$PersonalProfileCopyWithImpl;
@useResult
$Res call({
 String? firstName, String? firstSurname, String? secondSurname, String? phone, DateTime? birthDate, String? address, String? city, BolivianDepartment? department
});




}
/// @nodoc
class _$PersonalProfileCopyWithImpl<$Res>
    implements $PersonalProfileCopyWith<$Res> {
  _$PersonalProfileCopyWithImpl(this._self, this._then);

  final PersonalProfile _self;
  final $Res Function(PersonalProfile) _then;

/// Create a copy of PersonalProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = freezed,Object? firstSurname = freezed,Object? secondSurname = freezed,Object? phone = freezed,Object? birthDate = freezed,Object? address = freezed,Object? city = freezed,Object? department = freezed,}) {
  return _then(PersonalProfile(
firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,firstSurname: freezed == firstSurname ? _self.firstSurname : firstSurname // ignore: cast_nullable_to_non_nullable
as String?,secondSurname: freezed == secondSurname ? _self.secondSurname : secondSurname // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,department: freezed == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as BolivianDepartment?,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonalProfile].
extension PersonalProfilePatterns on PersonalProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonalProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonalProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonalProfile value)  $default,){
final _that = this;
switch (_that) {
case _PersonalProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonalProfile value)?  $default,){
final _that = this;
switch (_that) {
case _PersonalProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? firstName,  String? firstSurname,  String? secondSurname,  String? phone,  DateTime? birthDate,  String? address,  String? city,  BolivianDepartment? department)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonalProfile() when $default != null:
return $default(_that.firstName,_that.firstSurname,_that.secondSurname,_that.phone,_that.birthDate,_that.address,_that.city,_that.department);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? firstName,  String? firstSurname,  String? secondSurname,  String? phone,  DateTime? birthDate,  String? address,  String? city,  BolivianDepartment? department)  $default,) {final _that = this;
switch (_that) {
case _PersonalProfile():
return $default(_that.firstName,_that.firstSurname,_that.secondSurname,_that.phone,_that.birthDate,_that.address,_that.city,_that.department);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? firstName,  String? firstSurname,  String? secondSurname,  String? phone,  DateTime? birthDate,  String? address,  String? city,  BolivianDepartment? department)?  $default,) {final _that = this;
switch (_that) {
case _PersonalProfile() when $default != null:
return $default(_that.firstName,_that.firstSurname,_that.secondSurname,_that.phone,_that.birthDate,_that.address,_that.city,_that.department);case _:
  return null;

}
}

}

/// @nodoc


class _PersonalProfile implements PersonalProfile {
  const _PersonalProfile({this.firstName, this.firstSurname, this.secondSurname, this.phone, this.birthDate, this.address, this.city, this.department});
  

@override final  String? firstName;
@override final  String? firstSurname;
@override final  String? secondSurname;
@override final  String? phone;
@override final  DateTime? birthDate;
@override final  String? address;
@override final  String? city;
@override final  BolivianDepartment? department;

/// Create a copy of PersonalProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonalProfileCopyWith<_PersonalProfile> get copyWith => __$PersonalProfileCopyWithImpl<_PersonalProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonalProfile&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.firstSurname, firstSurname) || other.firstSurname == firstSurname)&&(identical(other.secondSurname, secondSurname) || other.secondSurname == secondSurname)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.department, department) || other.department == department));
}


@override
int get hashCode {
    return Object.hash(runtimeType,firstName,firstSurname,secondSurname,phone,birthDate,address,city,department);
}

@override
String toString() {
    return 'PersonalProfile(firstName: $firstName, firstSurname: $firstSurname, secondSurname: $secondSurname, phone: $phone, birthDate: $birthDate, address: $address, city: $city, department: $department)';
}


}

/// @nodoc
abstract mixin class _$PersonalProfileCopyWith<$Res> implements $PersonalProfileCopyWith<$Res> {
  factory _$PersonalProfileCopyWith(_PersonalProfile value, $Res Function(_PersonalProfile) _then) = __$PersonalProfileCopyWithImpl;
@override @useResult
$Res call({
 String? firstName, String? firstSurname, String? secondSurname, String? phone, DateTime? birthDate, String? address, String? city, BolivianDepartment? department
});




}
/// @nodoc
class __$PersonalProfileCopyWithImpl<$Res>
    implements _$PersonalProfileCopyWith<$Res> {
  __$PersonalProfileCopyWithImpl(this._self, this._then);

  final _PersonalProfile _self;
  final $Res Function(_PersonalProfile) _then;

/// Create a copy of PersonalProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = freezed,Object? firstSurname = freezed,Object? secondSurname = freezed,Object? phone = freezed,Object? birthDate = freezed,Object? address = freezed,Object? city = freezed,Object? department = freezed,}) {
  return _then(_PersonalProfile(
firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,firstSurname: freezed == firstSurname ? _self.firstSurname : firstSurname // ignore: cast_nullable_to_non_nullable
as String?,secondSurname: freezed == secondSurname ? _self.secondSurname : secondSurname // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,department: freezed == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as BolivianDepartment?,
  ));
}


}

// dart format on
