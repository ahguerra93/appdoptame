// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_shelter_row.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminShelterRow {

 String get id; String get name; String get city; AdminShelterStatus get status; bool get identityVerified; RepresentativeVerificationStatus? get identityStatus; ShelterCover? get cover;
/// Create a copy of AdminShelterRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminShelterRowCopyWith<AdminShelterRow> get copyWith => _$AdminShelterRowCopyWithImpl<AdminShelterRow>(this as AdminShelterRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminShelterRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminShelterRow&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.identityVerified, _this.identityVerified) || other.identityVerified == _this.identityVerified)&&(identical(other.identityStatus, _this.identityStatus) || other.identityStatus == _this.identityStatus)&&(identical(other.cover, _this.cover) || other.cover == _this.cover));
}


@override
int get hashCode {
  final _this = this as AdminShelterRow;
  return Object.hash(runtimeType,_this.id,_this.name,_this.city,_this.status,_this.identityVerified,_this.identityStatus,_this.cover);
}

@override
String toString() {
  final _this = this as AdminShelterRow;
  return 'AdminShelterRow(id: ${_this.id}, name: ${_this.name}, city: ${_this.city}, status: ${_this.status}, identityVerified: ${_this.identityVerified}, identityStatus: ${_this.identityStatus}, cover: ${_this.cover})';
}


}

/// @nodoc
abstract mixin class $AdminShelterRowCopyWith<$Res>  {
  factory $AdminShelterRowCopyWith(AdminShelterRow value, $Res Function(AdminShelterRow) _then) = _$AdminShelterRowCopyWithImpl;
@useResult
$Res call({
 String id, String name, String city, AdminShelterStatus status, bool identityVerified, RepresentativeVerificationStatus? identityStatus, ShelterCover? cover
});


$ShelterCoverCopyWith<$Res>? get cover;

}
/// @nodoc
class _$AdminShelterRowCopyWithImpl<$Res>
    implements $AdminShelterRowCopyWith<$Res> {
  _$AdminShelterRowCopyWithImpl(this._self, this._then);

  final AdminShelterRow _self;
  final $Res Function(AdminShelterRow) _then;

/// Create a copy of AdminShelterRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? city = null,Object? status = null,Object? identityVerified = null,Object? identityStatus = freezed,Object? cover = freezed,}) {
  return _then(AdminShelterRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdminShelterStatus,identityVerified: null == identityVerified ? _self.identityVerified : identityVerified // ignore: cast_nullable_to_non_nullable
as bool,identityStatus: freezed == identityStatus ? _self.identityStatus : identityStatus // ignore: cast_nullable_to_non_nullable
as RepresentativeVerificationStatus?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as ShelterCover?,
  ));
}
/// Create a copy of AdminShelterRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShelterCoverCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $ShelterCoverCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminShelterRow].
extension AdminShelterRowPatterns on AdminShelterRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminShelterRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminShelterRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminShelterRow value)  $default,){
final _that = this;
switch (_that) {
case _AdminShelterRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminShelterRow value)?  $default,){
final _that = this;
switch (_that) {
case _AdminShelterRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String city,  AdminShelterStatus status,  bool identityVerified,  RepresentativeVerificationStatus? identityStatus,  ShelterCover? cover)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminShelterRow() when $default != null:
return $default(_that.id,_that.name,_that.city,_that.status,_that.identityVerified,_that.identityStatus,_that.cover);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String city,  AdminShelterStatus status,  bool identityVerified,  RepresentativeVerificationStatus? identityStatus,  ShelterCover? cover)  $default,) {final _that = this;
switch (_that) {
case _AdminShelterRow():
return $default(_that.id,_that.name,_that.city,_that.status,_that.identityVerified,_that.identityStatus,_that.cover);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String city,  AdminShelterStatus status,  bool identityVerified,  RepresentativeVerificationStatus? identityStatus,  ShelterCover? cover)?  $default,) {final _that = this;
switch (_that) {
case _AdminShelterRow() when $default != null:
return $default(_that.id,_that.name,_that.city,_that.status,_that.identityVerified,_that.identityStatus,_that.cover);case _:
  return null;

}
}

}

/// @nodoc


class _AdminShelterRow extends AdminShelterRow {
  const _AdminShelterRow({required this.id, required this.name, required this.city, required this.status, this.identityVerified = false, this.identityStatus, this.cover}): super._();
  

@override final  String id;
@override final  String name;
@override final  String city;
@override final  AdminShelterStatus status;
@override@JsonKey() final  bool identityVerified;
@override final  RepresentativeVerificationStatus? identityStatus;
@override final  ShelterCover? cover;

/// Create a copy of AdminShelterRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminShelterRowCopyWith<_AdminShelterRow> get copyWith => __$AdminShelterRowCopyWithImpl<_AdminShelterRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminShelterRow&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.city, city) || other.city == city)&&(identical(other.status, status) || other.status == status)&&(identical(other.identityVerified, identityVerified) || other.identityVerified == identityVerified)&&(identical(other.identityStatus, identityStatus) || other.identityStatus == identityStatus)&&(identical(other.cover, cover) || other.cover == cover));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,city,status,identityVerified,identityStatus,cover);
}

@override
String toString() {
    return 'AdminShelterRow(id: $id, name: $name, city: $city, status: $status, identityVerified: $identityVerified, identityStatus: $identityStatus, cover: $cover)';
}


}

/// @nodoc
abstract mixin class _$AdminShelterRowCopyWith<$Res> implements $AdminShelterRowCopyWith<$Res> {
  factory _$AdminShelterRowCopyWith(_AdminShelterRow value, $Res Function(_AdminShelterRow) _then) = __$AdminShelterRowCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String city, AdminShelterStatus status, bool identityVerified, RepresentativeVerificationStatus? identityStatus, ShelterCover? cover
});


@override $ShelterCoverCopyWith<$Res>? get cover;

}
/// @nodoc
class __$AdminShelterRowCopyWithImpl<$Res>
    implements _$AdminShelterRowCopyWith<$Res> {
  __$AdminShelterRowCopyWithImpl(this._self, this._then);

  final _AdminShelterRow _self;
  final $Res Function(_AdminShelterRow) _then;

/// Create a copy of AdminShelterRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? city = null,Object? status = null,Object? identityVerified = null,Object? identityStatus = freezed,Object? cover = freezed,}) {
  return _then(_AdminShelterRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdminShelterStatus,identityVerified: null == identityVerified ? _self.identityVerified : identityVerified // ignore: cast_nullable_to_non_nullable
as bool,identityStatus: freezed == identityStatus ? _self.identityStatus : identityStatus // ignore: cast_nullable_to_non_nullable
as RepresentativeVerificationStatus?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as ShelterCover?,
  ));
}

/// Create a copy of AdminShelterRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShelterCoverCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $ShelterCoverCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}
}

/// @nodoc
mixin _$AdminShelterDetailRow {

 AdminShelterRow get shelter; String? get contactEmail; String get phone; String get address; String? get postalCode; DateTime? get reviewedAt; String? get rejectionReason;
/// Create a copy of AdminShelterDetailRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminShelterDetailRowCopyWith<AdminShelterDetailRow> get copyWith => _$AdminShelterDetailRowCopyWithImpl<AdminShelterDetailRow>(this as AdminShelterDetailRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminShelterDetailRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminShelterDetailRow&&(identical(other.shelter, _this.shelter) || other.shelter == _this.shelter)&&(identical(other.contactEmail, _this.contactEmail) || other.contactEmail == _this.contactEmail)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.postalCode, _this.postalCode) || other.postalCode == _this.postalCode)&&(identical(other.reviewedAt, _this.reviewedAt) || other.reviewedAt == _this.reviewedAt)&&(identical(other.rejectionReason, _this.rejectionReason) || other.rejectionReason == _this.rejectionReason));
}


@override
int get hashCode {
  final _this = this as AdminShelterDetailRow;
  return Object.hash(runtimeType,_this.shelter,_this.contactEmail,_this.phone,_this.address,_this.postalCode,_this.reviewedAt,_this.rejectionReason);
}



}

/// @nodoc
abstract mixin class $AdminShelterDetailRowCopyWith<$Res>  {
  factory $AdminShelterDetailRowCopyWith(AdminShelterDetailRow value, $Res Function(AdminShelterDetailRow) _then) = _$AdminShelterDetailRowCopyWithImpl;
@useResult
$Res call({
 AdminShelterRow shelter, String? contactEmail, String phone, String address, String? postalCode, DateTime? reviewedAt, String? rejectionReason
});


$AdminShelterRowCopyWith<$Res> get shelter;

}
/// @nodoc
class _$AdminShelterDetailRowCopyWithImpl<$Res>
    implements $AdminShelterDetailRowCopyWith<$Res> {
  _$AdminShelterDetailRowCopyWithImpl(this._self, this._then);

  final AdminShelterDetailRow _self;
  final $Res Function(AdminShelterDetailRow) _then;

/// Create a copy of AdminShelterDetailRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? shelter = null,Object? contactEmail = freezed,Object? phone = null,Object? address = null,Object? postalCode = freezed,Object? reviewedAt = freezed,Object? rejectionReason = freezed,}) {
  return _then(AdminShelterDetailRow(
shelter: null == shelter ? _self.shelter : shelter // ignore: cast_nullable_to_non_nullable
as AdminShelterRow,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of AdminShelterDetailRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminShelterRowCopyWith<$Res> get shelter {
  
  return $AdminShelterRowCopyWith<$Res>(_self.shelter, (value) {
    return _then(_self.copyWith(shelter: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminShelterDetailRow].
extension AdminShelterDetailRowPatterns on AdminShelterDetailRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminShelterDetailRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminShelterDetailRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminShelterDetailRow value)  $default,){
final _that = this;
switch (_that) {
case _AdminShelterDetailRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminShelterDetailRow value)?  $default,){
final _that = this;
switch (_that) {
case _AdminShelterDetailRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AdminShelterRow shelter,  String? contactEmail,  String phone,  String address,  String? postalCode,  DateTime? reviewedAt,  String? rejectionReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminShelterDetailRow() when $default != null:
return $default(_that.shelter,_that.contactEmail,_that.phone,_that.address,_that.postalCode,_that.reviewedAt,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AdminShelterRow shelter,  String? contactEmail,  String phone,  String address,  String? postalCode,  DateTime? reviewedAt,  String? rejectionReason)  $default,) {final _that = this;
switch (_that) {
case _AdminShelterDetailRow():
return $default(_that.shelter,_that.contactEmail,_that.phone,_that.address,_that.postalCode,_that.reviewedAt,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AdminShelterRow shelter,  String? contactEmail,  String phone,  String address,  String? postalCode,  DateTime? reviewedAt,  String? rejectionReason)?  $default,) {final _that = this;
switch (_that) {
case _AdminShelterDetailRow() when $default != null:
return $default(_that.shelter,_that.contactEmail,_that.phone,_that.address,_that.postalCode,_that.reviewedAt,_that.rejectionReason);case _:
  return null;

}
}

}

/// @nodoc


class _AdminShelterDetailRow extends AdminShelterDetailRow {
  const _AdminShelterDetailRow({required this.shelter, required this.contactEmail, required this.phone, required this.address, this.postalCode, this.reviewedAt, this.rejectionReason}): super._();
  

@override final  AdminShelterRow shelter;
@override final  String? contactEmail;
@override final  String phone;
@override final  String address;
@override final  String? postalCode;
@override final  DateTime? reviewedAt;
@override final  String? rejectionReason;

/// Create a copy of AdminShelterDetailRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminShelterDetailRowCopyWith<_AdminShelterDetailRow> get copyWith => __$AdminShelterDetailRowCopyWithImpl<_AdminShelterDetailRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminShelterDetailRow&&(identical(other.shelter, shelter) || other.shelter == shelter)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.reviewedAt, reviewedAt) || other.reviewedAt == reviewedAt)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,shelter,contactEmail,phone,address,postalCode,reviewedAt,rejectionReason);
}



}

/// @nodoc
abstract mixin class _$AdminShelterDetailRowCopyWith<$Res> implements $AdminShelterDetailRowCopyWith<$Res> {
  factory _$AdminShelterDetailRowCopyWith(_AdminShelterDetailRow value, $Res Function(_AdminShelterDetailRow) _then) = __$AdminShelterDetailRowCopyWithImpl;
@override @useResult
$Res call({
 AdminShelterRow shelter, String? contactEmail, String phone, String address, String? postalCode, DateTime? reviewedAt, String? rejectionReason
});


@override $AdminShelterRowCopyWith<$Res> get shelter;

}
/// @nodoc
class __$AdminShelterDetailRowCopyWithImpl<$Res>
    implements _$AdminShelterDetailRowCopyWith<$Res> {
  __$AdminShelterDetailRowCopyWithImpl(this._self, this._then);

  final _AdminShelterDetailRow _self;
  final $Res Function(_AdminShelterDetailRow) _then;

/// Create a copy of AdminShelterDetailRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? shelter = null,Object? contactEmail = freezed,Object? phone = null,Object? address = null,Object? postalCode = freezed,Object? reviewedAt = freezed,Object? rejectionReason = freezed,}) {
  return _then(_AdminShelterDetailRow(
shelter: null == shelter ? _self.shelter : shelter // ignore: cast_nullable_to_non_nullable
as AdminShelterRow,contactEmail: freezed == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String?,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of AdminShelterDetailRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminShelterRowCopyWith<$Res> get shelter {
  
  return $AdminShelterRowCopyWith<$Res>(_self.shelter, (value) {
    return _then(_self.copyWith(shelter: value));
  });
}
}

// dart format on
