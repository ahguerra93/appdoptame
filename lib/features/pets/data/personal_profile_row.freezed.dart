// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'personal_profile_row.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PersonalProfileRow {

 String? get firstName; String? get firstSurname; String? get secondSurname; String? get phone; String? get birthDate; String? get address; String? get city; String? get department;
/// Create a copy of PersonalProfileRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonalProfileRowCopyWith<PersonalProfileRow> get copyWith => _$PersonalProfileRowCopyWithImpl<PersonalProfileRow>(this as PersonalProfileRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PersonalProfileRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonalProfileRow&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.firstSurname, _this.firstSurname) || other.firstSurname == _this.firstSurname)&&(identical(other.secondSurname, _this.secondSurname) || other.secondSurname == _this.secondSurname)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.department, _this.department) || other.department == _this.department));
}


@override
int get hashCode {
  final _this = this as PersonalProfileRow;
  return Object.hash(runtimeType,_this.firstName,_this.firstSurname,_this.secondSurname,_this.phone,_this.birthDate,_this.address,_this.city,_this.department);
}

@override
String toString() {
  final _this = this as PersonalProfileRow;
  return 'PersonalProfileRow(firstName: ${_this.firstName}, firstSurname: ${_this.firstSurname}, secondSurname: ${_this.secondSurname}, phone: ${_this.phone}, birthDate: ${_this.birthDate}, address: ${_this.address}, city: ${_this.city}, department: ${_this.department})';
}


}

/// @nodoc
abstract mixin class $PersonalProfileRowCopyWith<$Res>  {
  factory $PersonalProfileRowCopyWith(PersonalProfileRow value, $Res Function(PersonalProfileRow) _then) = _$PersonalProfileRowCopyWithImpl;
@useResult
$Res call({
 String? firstName, String? firstSurname, String? secondSurname, String? phone, String? birthDate, String? address, String? city, String? department
});




}
/// @nodoc
class _$PersonalProfileRowCopyWithImpl<$Res>
    implements $PersonalProfileRowCopyWith<$Res> {
  _$PersonalProfileRowCopyWithImpl(this._self, this._then);

  final PersonalProfileRow _self;
  final $Res Function(PersonalProfileRow) _then;

/// Create a copy of PersonalProfileRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = freezed,Object? firstSurname = freezed,Object? secondSurname = freezed,Object? phone = freezed,Object? birthDate = freezed,Object? address = freezed,Object? city = freezed,Object? department = freezed,}) {
  return _then(PersonalProfileRow(
firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,firstSurname: freezed == firstSurname ? _self.firstSurname : firstSurname // ignore: cast_nullable_to_non_nullable
as String?,secondSurname: freezed == secondSurname ? _self.secondSurname : secondSurname // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,department: freezed == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonalProfileRow].
extension PersonalProfileRowPatterns on PersonalProfileRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonalProfileRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonalProfileRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonalProfileRow value)  $default,){
final _that = this;
switch (_that) {
case _PersonalProfileRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonalProfileRow value)?  $default,){
final _that = this;
switch (_that) {
case _PersonalProfileRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? firstName,  String? firstSurname,  String? secondSurname,  String? phone,  String? birthDate,  String? address,  String? city,  String? department)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonalProfileRow() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? firstName,  String? firstSurname,  String? secondSurname,  String? phone,  String? birthDate,  String? address,  String? city,  String? department)  $default,) {final _that = this;
switch (_that) {
case _PersonalProfileRow():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? firstName,  String? firstSurname,  String? secondSurname,  String? phone,  String? birthDate,  String? address,  String? city,  String? department)?  $default,) {final _that = this;
switch (_that) {
case _PersonalProfileRow() when $default != null:
return $default(_that.firstName,_that.firstSurname,_that.secondSurname,_that.phone,_that.birthDate,_that.address,_that.city,_that.department);case _:
  return null;

}
}

}

/// @nodoc


class _PersonalProfileRow extends PersonalProfileRow {
  const _PersonalProfileRow({this.firstName, this.firstSurname, this.secondSurname, this.phone, this.birthDate, this.address, this.city, this.department}): super._();
  

@override final  String? firstName;
@override final  String? firstSurname;
@override final  String? secondSurname;
@override final  String? phone;
@override final  String? birthDate;
@override final  String? address;
@override final  String? city;
@override final  String? department;

/// Create a copy of PersonalProfileRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonalProfileRowCopyWith<_PersonalProfileRow> get copyWith => __$PersonalProfileRowCopyWithImpl<_PersonalProfileRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonalProfileRow&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.firstSurname, firstSurname) || other.firstSurname == firstSurname)&&(identical(other.secondSurname, secondSurname) || other.secondSurname == secondSurname)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.department, department) || other.department == department));
}


@override
int get hashCode {
    return Object.hash(runtimeType,firstName,firstSurname,secondSurname,phone,birthDate,address,city,department);
}

@override
String toString() {
    return 'PersonalProfileRow(firstName: $firstName, firstSurname: $firstSurname, secondSurname: $secondSurname, phone: $phone, birthDate: $birthDate, address: $address, city: $city, department: $department)';
}


}

/// @nodoc
abstract mixin class _$PersonalProfileRowCopyWith<$Res> implements $PersonalProfileRowCopyWith<$Res> {
  factory _$PersonalProfileRowCopyWith(_PersonalProfileRow value, $Res Function(_PersonalProfileRow) _then) = __$PersonalProfileRowCopyWithImpl;
@override @useResult
$Res call({
 String? firstName, String? firstSurname, String? secondSurname, String? phone, String? birthDate, String? address, String? city, String? department
});




}
/// @nodoc
class __$PersonalProfileRowCopyWithImpl<$Res>
    implements _$PersonalProfileRowCopyWith<$Res> {
  __$PersonalProfileRowCopyWithImpl(this._self, this._then);

  final _PersonalProfileRow _self;
  final $Res Function(_PersonalProfileRow) _then;

/// Create a copy of PersonalProfileRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = freezed,Object? firstSurname = freezed,Object? secondSurname = freezed,Object? phone = freezed,Object? birthDate = freezed,Object? address = freezed,Object? city = freezed,Object? department = freezed,}) {
  return _then(_PersonalProfileRow(
firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,firstSurname: freezed == firstSurname ? _self.firstSurname : firstSurname // ignore: cast_nullable_to_non_nullable
as String?,secondSurname: freezed == secondSurname ? _self.secondSurname : secondSurname // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,department: freezed == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
