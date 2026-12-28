// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shelter_registration.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShelterRegistrationDetails {

 String get name; String get phone; String? get contactEmail; String get address; String get city; String? get postalCode; BolivianDepartment? get department;
/// Create a copy of ShelterRegistrationDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelterRegistrationDetailsCopyWith<ShelterRegistrationDetails> get copyWith => _$ShelterRegistrationDetailsCopyWithImpl<ShelterRegistrationDetails>(this as ShelterRegistrationDetails, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShelterRegistrationDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelterRegistrationDetails&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.contactEmail, _this.contactEmail) || other.contactEmail == _this.contactEmail)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.postalCode, _this.postalCode) || other.postalCode == _this.postalCode)&&(identical(other.department, _this.department) || other.department == _this.department));
}


@override
int get hashCode {
  final _this = this as ShelterRegistrationDetails;
  return Object.hash(runtimeType,_this.name,_this.phone,_this.contactEmail,_this.address,_this.city,_this.postalCode,_this.department);
}

@override
String toString() {
  final _this = this as ShelterRegistrationDetails;
  return 'ShelterRegistrationDetails(name: ${_this.name}, phone: ${_this.phone}, contactEmail: ${_this.contactEmail}, address: ${_this.address}, city: ${_this.city}, postalCode: ${_this.postalCode}, department: ${_this.department})';
}


}

/// @nodoc
abstract mixin class $ShelterRegistrationDetailsCopyWith<$Res>  {
  factory $ShelterRegistrationDetailsCopyWith(ShelterRegistrationDetails value, $Res Function(ShelterRegistrationDetails) _then) = _$ShelterRegistrationDetailsCopyWithImpl;
@useResult
$Res call({
 String name, String phone, String? contactEmail, String address, String city, String? postalCode, BolivianDepartment? department
});




}
/// @nodoc
class _$ShelterRegistrationDetailsCopyWithImpl<$Res>
    implements $ShelterRegistrationDetailsCopyWith<$Res> {
  _$ShelterRegistrationDetailsCopyWithImpl(this._self, this._then);

  final ShelterRegistrationDetails _self;
  final $Res Function(ShelterRegistrationDetails) _then;

/// Create a copy of ShelterRegistrationDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phone = null,Object? contactEmail = freezed,Object? address = null,Object? city = null,Object? postalCode = freezed,Object? department = freezed,}) {
  return _then(ShelterRegistrationDetails(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,department: freezed == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as BolivianDepartment?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShelterRegistrationDetails].
extension ShelterRegistrationDetailsPatterns on ShelterRegistrationDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelterRegistrationDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelterRegistrationDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelterRegistrationDetails value)  $default,){
final _that = this;
switch (_that) {
case _ShelterRegistrationDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelterRegistrationDetails value)?  $default,){
final _that = this;
switch (_that) {
case _ShelterRegistrationDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String phone,  String? contactEmail,  String address,  String city,  String? postalCode,  BolivianDepartment? department)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShelterRegistrationDetails() when $default != null:
return $default(_that.name,_that.phone,_that.contactEmail,_that.address,_that.city,_that.postalCode,_that.department);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String phone,  String? contactEmail,  String address,  String city,  String? postalCode,  BolivianDepartment? department)  $default,) {final _that = this;
switch (_that) {
case _ShelterRegistrationDetails():
return $default(_that.name,_that.phone,_that.contactEmail,_that.address,_that.city,_that.postalCode,_that.department);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String phone,  String? contactEmail,  String address,  String city,  String? postalCode,  BolivianDepartment? department)?  $default,) {final _that = this;
switch (_that) {
case _ShelterRegistrationDetails() when $default != null:
return $default(_that.name,_that.phone,_that.contactEmail,_that.address,_that.city,_that.postalCode,_that.department);case _:
  return null;

}
}

}

/// @nodoc


class _ShelterRegistrationDetails implements ShelterRegistrationDetails {
  const _ShelterRegistrationDetails({required this.name, required this.phone, this.contactEmail, required this.address, required this.city, this.postalCode, this.department});
  

@override final  String name;
@override final  String phone;
@override final  String? contactEmail;
@override final  String address;
@override final  String city;
@override final  String? postalCode;
@override final  BolivianDepartment? department;

/// Create a copy of ShelterRegistrationDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelterRegistrationDetailsCopyWith<_ShelterRegistrationDetails> get copyWith => __$ShelterRegistrationDetailsCopyWithImpl<_ShelterRegistrationDetails>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelterRegistrationDetails&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.department, department) || other.department == department));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,phone,contactEmail,address,city,postalCode,department);
}

@override
String toString() {
    return 'ShelterRegistrationDetails(name: $name, phone: $phone, contactEmail: $contactEmail, address: $address, city: $city, postalCode: $postalCode, department: $department)';
}


}

/// @nodoc
abstract mixin class _$ShelterRegistrationDetailsCopyWith<$Res> implements $ShelterRegistrationDetailsCopyWith<$Res> {
  factory _$ShelterRegistrationDetailsCopyWith(_ShelterRegistrationDetails value, $Res Function(_ShelterRegistrationDetails) _then) = __$ShelterRegistrationDetailsCopyWithImpl;
@override @useResult
$Res call({
 String name, String phone, String? contactEmail, String address, String city, String? postalCode, BolivianDepartment? department
});




}
/// @nodoc
class __$ShelterRegistrationDetailsCopyWithImpl<$Res>
    implements _$ShelterRegistrationDetailsCopyWith<$Res> {
  __$ShelterRegistrationDetailsCopyWithImpl(this._self, this._then);

  final _ShelterRegistrationDetails _self;
  final $Res Function(_ShelterRegistrationDetails) _then;

/// Create a copy of ShelterRegistrationDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = null,Object? contactEmail = freezed,Object? address = null,Object? city = null,Object? postalCode = freezed,Object? department = freezed,}) {
  return _then(_ShelterRegistrationDetails(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,department: freezed == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as BolivianDepartment?,
  ));
}


}

/// @nodoc
mixin _$ShelterRegistration {

 String get id; ShelterRegistrationStatus get status; ShelterRegistrationDetails get details; bool get identityVerified; String? get rejectionReason;
/// Create a copy of ShelterRegistration
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelterRegistrationCopyWith<ShelterRegistration> get copyWith => _$ShelterRegistrationCopyWithImpl<ShelterRegistration>(this as ShelterRegistration, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShelterRegistration;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelterRegistration&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.identityVerified, _this.identityVerified) || other.identityVerified == _this.identityVerified)&&(identical(other.rejectionReason, _this.rejectionReason) || other.rejectionReason == _this.rejectionReason));
}


@override
int get hashCode {
  final _this = this as ShelterRegistration;
  return Object.hash(runtimeType,_this.id,_this.status,_this.details,_this.identityVerified,_this.rejectionReason);
}

@override
String toString() {
  final _this = this as ShelterRegistration;
  return 'ShelterRegistration(id: ${_this.id}, status: ${_this.status}, details: ${_this.details}, identityVerified: ${_this.identityVerified}, rejectionReason: ${_this.rejectionReason})';
}


}

/// @nodoc
abstract mixin class $ShelterRegistrationCopyWith<$Res>  {
  factory $ShelterRegistrationCopyWith(ShelterRegistration value, $Res Function(ShelterRegistration) _then) = _$ShelterRegistrationCopyWithImpl;
@useResult
$Res call({
 String id, ShelterRegistrationStatus status, ShelterRegistrationDetails details, bool identityVerified, String? rejectionReason
});


$ShelterRegistrationDetailsCopyWith<$Res> get details;

}
/// @nodoc
class _$ShelterRegistrationCopyWithImpl<$Res>
    implements $ShelterRegistrationCopyWith<$Res> {
  _$ShelterRegistrationCopyWithImpl(this._self, this._then);

  final ShelterRegistration _self;
  final $Res Function(ShelterRegistration) _then;

/// Create a copy of ShelterRegistration
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? details = null,Object? identityVerified = null,Object? rejectionReason = freezed,}) {
  return _then(ShelterRegistration(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShelterRegistrationStatus,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as ShelterRegistrationDetails,identityVerified: null == identityVerified ? _self.identityVerified : identityVerified // ignore: cast_nullable_to_non_nullable
as bool,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ShelterRegistration
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShelterRegistrationDetailsCopyWith<$Res> get details {
  
  return $ShelterRegistrationDetailsCopyWith<$Res>(_self.details, (value) {
    return _then(_self.copyWith(details: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShelterRegistration].
extension ShelterRegistrationPatterns on ShelterRegistration {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelterRegistration value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelterRegistration() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelterRegistration value)  $default,){
final _that = this;
switch (_that) {
case _ShelterRegistration():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelterRegistration value)?  $default,){
final _that = this;
switch (_that) {
case _ShelterRegistration() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ShelterRegistrationStatus status,  ShelterRegistrationDetails details,  bool identityVerified,  String? rejectionReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShelterRegistration() when $default != null:
return $default(_that.id,_that.status,_that.details,_that.identityVerified,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ShelterRegistrationStatus status,  ShelterRegistrationDetails details,  bool identityVerified,  String? rejectionReason)  $default,) {final _that = this;
switch (_that) {
case _ShelterRegistration():
return $default(_that.id,_that.status,_that.details,_that.identityVerified,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ShelterRegistrationStatus status,  ShelterRegistrationDetails details,  bool identityVerified,  String? rejectionReason)?  $default,) {final _that = this;
switch (_that) {
case _ShelterRegistration() when $default != null:
return $default(_that.id,_that.status,_that.details,_that.identityVerified,_that.rejectionReason);case _:
  return null;

}
}

}

/// @nodoc


class _ShelterRegistration implements ShelterRegistration {
  const _ShelterRegistration({required this.id, required this.status, required this.details, this.identityVerified = false, this.rejectionReason});
  

@override final  String id;
@override final  ShelterRegistrationStatus status;
@override final  ShelterRegistrationDetails details;
@override@JsonKey() final  bool identityVerified;
@override final  String? rejectionReason;

/// Create a copy of ShelterRegistration
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelterRegistrationCopyWith<_ShelterRegistration> get copyWith => __$ShelterRegistrationCopyWithImpl<_ShelterRegistration>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelterRegistration&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.details, details) || other.details == details)&&(identical(other.identityVerified, identityVerified) || other.identityVerified == identityVerified)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,status,details,identityVerified,rejectionReason);
}

@override
String toString() {
    return 'ShelterRegistration(id: $id, status: $status, details: $details, identityVerified: $identityVerified, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class _$ShelterRegistrationCopyWith<$Res> implements $ShelterRegistrationCopyWith<$Res> {
  factory _$ShelterRegistrationCopyWith(_ShelterRegistration value, $Res Function(_ShelterRegistration) _then) = __$ShelterRegistrationCopyWithImpl;
@override @useResult
$Res call({
 String id, ShelterRegistrationStatus status, ShelterRegistrationDetails details, bool identityVerified, String? rejectionReason
});


@override $ShelterRegistrationDetailsCopyWith<$Res> get details;

}
/// @nodoc
class __$ShelterRegistrationCopyWithImpl<$Res>
    implements _$ShelterRegistrationCopyWith<$Res> {
  __$ShelterRegistrationCopyWithImpl(this._self, this._then);

  final _ShelterRegistration _self;
  final $Res Function(_ShelterRegistration) _then;

/// Create a copy of ShelterRegistration
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? details = null,Object? identityVerified = null,Object? rejectionReason = freezed,}) {
  return _then(_ShelterRegistration(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShelterRegistrationStatus,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as ShelterRegistrationDetails,identityVerified: null == identityVerified ? _self.identityVerified : identityVerified // ignore: cast_nullable_to_non_nullable
as bool,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ShelterRegistration
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShelterRegistrationDetailsCopyWith<$Res> get details {
  
  return $ShelterRegistrationDetailsCopyWith<$Res>(_self.details, (value) {
    return _then(_self.copyWith(details: value));
  });
}
}

/// @nodoc
mixin _$ShelterRegistrationPhoto {

 String get objectKey; int get position; Uri? get previewUrl;
/// Create a copy of ShelterRegistrationPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelterRegistrationPhotoCopyWith<ShelterRegistrationPhoto> get copyWith => _$ShelterRegistrationPhotoCopyWithImpl<ShelterRegistrationPhoto>(this as ShelterRegistrationPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShelterRegistrationPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelterRegistrationPhoto&&(identical(other.objectKey, _this.objectKey) || other.objectKey == _this.objectKey)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.previewUrl, _this.previewUrl) || other.previewUrl == _this.previewUrl));
}


@override
int get hashCode {
  final _this = this as ShelterRegistrationPhoto;
  return Object.hash(runtimeType,_this.objectKey,_this.position,_this.previewUrl);
}

@override
String toString() {
  final _this = this as ShelterRegistrationPhoto;
  return 'ShelterRegistrationPhoto(objectKey: ${_this.objectKey}, position: ${_this.position}, previewUrl: ${_this.previewUrl})';
}


}

/// @nodoc
abstract mixin class $ShelterRegistrationPhotoCopyWith<$Res>  {
  factory $ShelterRegistrationPhotoCopyWith(ShelterRegistrationPhoto value, $Res Function(ShelterRegistrationPhoto) _then) = _$ShelterRegistrationPhotoCopyWithImpl;
@useResult
$Res call({
 String objectKey, int position, Uri? previewUrl
});




}
/// @nodoc
class _$ShelterRegistrationPhotoCopyWithImpl<$Res>
    implements $ShelterRegistrationPhotoCopyWith<$Res> {
  _$ShelterRegistrationPhotoCopyWithImpl(this._self, this._then);

  final ShelterRegistrationPhoto _self;
  final $Res Function(ShelterRegistrationPhoto) _then;

/// Create a copy of ShelterRegistrationPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? objectKey = null,Object? position = null,Object? previewUrl = freezed,}) {
  return _then(ShelterRegistrationPhoto(
objectKey: null == objectKey ? _self.objectKey : objectKey // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,previewUrl: freezed == previewUrl ? _self.previewUrl : previewUrl // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShelterRegistrationPhoto].
extension ShelterRegistrationPhotoPatterns on ShelterRegistrationPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelterRegistrationPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelterRegistrationPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelterRegistrationPhoto value)  $default,){
final _that = this;
switch (_that) {
case _ShelterRegistrationPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelterRegistrationPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _ShelterRegistrationPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String objectKey,  int position,  Uri? previewUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShelterRegistrationPhoto() when $default != null:
return $default(_that.objectKey,_that.position,_that.previewUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String objectKey,  int position,  Uri? previewUrl)  $default,) {final _that = this;
switch (_that) {
case _ShelterRegistrationPhoto():
return $default(_that.objectKey,_that.position,_that.previewUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String objectKey,  int position,  Uri? previewUrl)?  $default,) {final _that = this;
switch (_that) {
case _ShelterRegistrationPhoto() when $default != null:
return $default(_that.objectKey,_that.position,_that.previewUrl);case _:
  return null;

}
}

}

/// @nodoc


class _ShelterRegistrationPhoto implements ShelterRegistrationPhoto {
  const _ShelterRegistrationPhoto({required this.objectKey, required this.position, this.previewUrl});
  

@override final  String objectKey;
@override final  int position;
@override final  Uri? previewUrl;

/// Create a copy of ShelterRegistrationPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelterRegistrationPhotoCopyWith<_ShelterRegistrationPhoto> get copyWith => __$ShelterRegistrationPhotoCopyWithImpl<_ShelterRegistrationPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelterRegistrationPhoto&&(identical(other.objectKey, objectKey) || other.objectKey == objectKey)&&(identical(other.position, position) || other.position == position)&&(identical(other.previewUrl, previewUrl) || other.previewUrl == previewUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,objectKey,position,previewUrl);
}

@override
String toString() {
    return 'ShelterRegistrationPhoto(objectKey: $objectKey, position: $position, previewUrl: $previewUrl)';
}


}

/// @nodoc
abstract mixin class _$ShelterRegistrationPhotoCopyWith<$Res> implements $ShelterRegistrationPhotoCopyWith<$Res> {
  factory _$ShelterRegistrationPhotoCopyWith(_ShelterRegistrationPhoto value, $Res Function(_ShelterRegistrationPhoto) _then) = __$ShelterRegistrationPhotoCopyWithImpl;
@override @useResult
$Res call({
 String objectKey, int position, Uri? previewUrl
});




}
/// @nodoc
class __$ShelterRegistrationPhotoCopyWithImpl<$Res>
    implements _$ShelterRegistrationPhotoCopyWith<$Res> {
  __$ShelterRegistrationPhotoCopyWithImpl(this._self, this._then);

  final _ShelterRegistrationPhoto _self;
  final $Res Function(_ShelterRegistrationPhoto) _then;

/// Create a copy of ShelterRegistrationPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? objectKey = null,Object? position = null,Object? previewUrl = freezed,}) {
  return _then(_ShelterRegistrationPhoto(
objectKey: null == objectKey ? _self.objectKey : objectKey // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,previewUrl: freezed == previewUrl ? _self.previewUrl : previewUrl // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}


}

// dart format on
