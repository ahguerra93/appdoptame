// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_shelter_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminShelterRequest {

 String get id; String get name; String get city; AdminShelterStatus get status;
/// Create a copy of AdminShelterRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminShelterRequestCopyWith<AdminShelterRequest> get copyWith => _$AdminShelterRequestCopyWithImpl<AdminShelterRequest>(this as AdminShelterRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminShelterRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminShelterRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.status, _this.status) || other.status == _this.status));
}


@override
int get hashCode {
  final _this = this as AdminShelterRequest;
  return Object.hash(runtimeType,_this.id,_this.name,_this.city,_this.status);
}

@override
String toString() {
  final _this = this as AdminShelterRequest;
  return 'AdminShelterRequest(id: ${_this.id}, name: ${_this.name}, city: ${_this.city}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $AdminShelterRequestCopyWith<$Res>  {
  factory $AdminShelterRequestCopyWith(AdminShelterRequest value, $Res Function(AdminShelterRequest) _then) = _$AdminShelterRequestCopyWithImpl;
@useResult
$Res call({
 String id, String name, String city, AdminShelterStatus status
});




}
/// @nodoc
class _$AdminShelterRequestCopyWithImpl<$Res>
    implements $AdminShelterRequestCopyWith<$Res> {
  _$AdminShelterRequestCopyWithImpl(this._self, this._then);

  final AdminShelterRequest _self;
  final $Res Function(AdminShelterRequest) _then;

/// Create a copy of AdminShelterRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? city = null,Object? status = null,}) {
  return _then(AdminShelterRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdminShelterStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminShelterRequest].
extension AdminShelterRequestPatterns on AdminShelterRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminShelterRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminShelterRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminShelterRequest value)  $default,){
final _that = this;
switch (_that) {
case _AdminShelterRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminShelterRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AdminShelterRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String city,  AdminShelterStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminShelterRequest() when $default != null:
return $default(_that.id,_that.name,_that.city,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String city,  AdminShelterStatus status)  $default,) {final _that = this;
switch (_that) {
case _AdminShelterRequest():
return $default(_that.id,_that.name,_that.city,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String city,  AdminShelterStatus status)?  $default,) {final _that = this;
switch (_that) {
case _AdminShelterRequest() when $default != null:
return $default(_that.id,_that.name,_that.city,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _AdminShelterRequest implements AdminShelterRequest {
  const _AdminShelterRequest({required this.id, required this.name, required this.city, required this.status});
  

@override final  String id;
@override final  String name;
@override final  String city;
@override final  AdminShelterStatus status;

/// Create a copy of AdminShelterRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminShelterRequestCopyWith<_AdminShelterRequest> get copyWith => __$AdminShelterRequestCopyWithImpl<_AdminShelterRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminShelterRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.city, city) || other.city == city)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,city,status);
}

@override
String toString() {
    return 'AdminShelterRequest(id: $id, name: $name, city: $city, status: $status)';
}


}

/// @nodoc
abstract mixin class _$AdminShelterRequestCopyWith<$Res> implements $AdminShelterRequestCopyWith<$Res> {
  factory _$AdminShelterRequestCopyWith(_AdminShelterRequest value, $Res Function(_AdminShelterRequest) _then) = __$AdminShelterRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String city, AdminShelterStatus status
});




}
/// @nodoc
class __$AdminShelterRequestCopyWithImpl<$Res>
    implements _$AdminShelterRequestCopyWith<$Res> {
  __$AdminShelterRequestCopyWithImpl(this._self, this._then);

  final _AdminShelterRequest _self;
  final $Res Function(_AdminShelterRequest) _then;

/// Create a copy of AdminShelterRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? city = null,Object? status = null,}) {
  return _then(_AdminShelterRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdminShelterStatus,
  ));
}


}

/// @nodoc
mixin _$AdminShelterDetails {

 AdminShelterRequest get request; String get contactEmail; String get phone; String get address; String? get postalCode; DateTime? get reviewedAt; String? get rejectionReason; RepresentativeVerificationStatus? get verificationStatus;
/// Create a copy of AdminShelterDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminShelterDetailsCopyWith<AdminShelterDetails> get copyWith => _$AdminShelterDetailsCopyWithImpl<AdminShelterDetails>(this as AdminShelterDetails, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminShelterDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminShelterDetails&&(identical(other.request, _this.request) || other.request == _this.request)&&(identical(other.contactEmail, _this.contactEmail) || other.contactEmail == _this.contactEmail)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.postalCode, _this.postalCode) || other.postalCode == _this.postalCode)&&(identical(other.reviewedAt, _this.reviewedAt) || other.reviewedAt == _this.reviewedAt)&&(identical(other.rejectionReason, _this.rejectionReason) || other.rejectionReason == _this.rejectionReason)&&(identical(other.verificationStatus, _this.verificationStatus) || other.verificationStatus == _this.verificationStatus));
}


@override
int get hashCode {
  final _this = this as AdminShelterDetails;
  return Object.hash(runtimeType,_this.request,_this.contactEmail,_this.phone,_this.address,_this.postalCode,_this.reviewedAt,_this.rejectionReason,_this.verificationStatus);
}



}

/// @nodoc
abstract mixin class $AdminShelterDetailsCopyWith<$Res>  {
  factory $AdminShelterDetailsCopyWith(AdminShelterDetails value, $Res Function(AdminShelterDetails) _then) = _$AdminShelterDetailsCopyWithImpl;
@useResult
$Res call({
 AdminShelterRequest request, String contactEmail, String phone, String address, String? postalCode, DateTime? reviewedAt, String? rejectionReason, RepresentativeVerificationStatus? verificationStatus
});


$AdminShelterRequestCopyWith<$Res> get request;

}
/// @nodoc
class _$AdminShelterDetailsCopyWithImpl<$Res>
    implements $AdminShelterDetailsCopyWith<$Res> {
  _$AdminShelterDetailsCopyWithImpl(this._self, this._then);

  final AdminShelterDetails _self;
  final $Res Function(AdminShelterDetails) _then;

/// Create a copy of AdminShelterDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? request = null,Object? contactEmail = null,Object? phone = null,Object? address = null,Object? postalCode = freezed,Object? reviewedAt = freezed,Object? rejectionReason = freezed,Object? verificationStatus = freezed,}) {
  return _then(AdminShelterDetails(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as AdminShelterRequest,contactEmail: null == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,verificationStatus: freezed == verificationStatus ? _self.verificationStatus : verificationStatus // ignore: cast_nullable_to_non_nullable
as RepresentativeVerificationStatus?,
  ));
}
/// Create a copy of AdminShelterDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminShelterRequestCopyWith<$Res> get request {
  
  return $AdminShelterRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminShelterDetails].
extension AdminShelterDetailsPatterns on AdminShelterDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminShelterDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminShelterDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminShelterDetails value)  $default,){
final _that = this;
switch (_that) {
case _AdminShelterDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminShelterDetails value)?  $default,){
final _that = this;
switch (_that) {
case _AdminShelterDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AdminShelterRequest request,  String contactEmail,  String phone,  String address,  String? postalCode,  DateTime? reviewedAt,  String? rejectionReason,  RepresentativeVerificationStatus? verificationStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminShelterDetails() when $default != null:
return $default(_that.request,_that.contactEmail,_that.phone,_that.address,_that.postalCode,_that.reviewedAt,_that.rejectionReason,_that.verificationStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AdminShelterRequest request,  String contactEmail,  String phone,  String address,  String? postalCode,  DateTime? reviewedAt,  String? rejectionReason,  RepresentativeVerificationStatus? verificationStatus)  $default,) {final _that = this;
switch (_that) {
case _AdminShelterDetails():
return $default(_that.request,_that.contactEmail,_that.phone,_that.address,_that.postalCode,_that.reviewedAt,_that.rejectionReason,_that.verificationStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AdminShelterRequest request,  String contactEmail,  String phone,  String address,  String? postalCode,  DateTime? reviewedAt,  String? rejectionReason,  RepresentativeVerificationStatus? verificationStatus)?  $default,) {final _that = this;
switch (_that) {
case _AdminShelterDetails() when $default != null:
return $default(_that.request,_that.contactEmail,_that.phone,_that.address,_that.postalCode,_that.reviewedAt,_that.rejectionReason,_that.verificationStatus);case _:
  return null;

}
}

}

/// @nodoc


class _AdminShelterDetails implements AdminShelterDetails {
  const _AdminShelterDetails({required this.request, required this.contactEmail, required this.phone, required this.address, this.postalCode, this.reviewedAt, this.rejectionReason, this.verificationStatus});
  

@override final  AdminShelterRequest request;
@override final  String contactEmail;
@override final  String phone;
@override final  String address;
@override final  String? postalCode;
@override final  DateTime? reviewedAt;
@override final  String? rejectionReason;
@override final  RepresentativeVerificationStatus? verificationStatus;

/// Create a copy of AdminShelterDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminShelterDetailsCopyWith<_AdminShelterDetails> get copyWith => __$AdminShelterDetailsCopyWithImpl<_AdminShelterDetails>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminShelterDetails&&(identical(other.request, request) || other.request == request)&&(identical(other.contactEmail, contactEmail) || other.contactEmail == contactEmail)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.address, address) || other.address == address)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.reviewedAt, reviewedAt) || other.reviewedAt == reviewedAt)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.verificationStatus, verificationStatus) || other.verificationStatus == verificationStatus));
}


@override
int get hashCode {
    return Object.hash(runtimeType,request,contactEmail,phone,address,postalCode,reviewedAt,rejectionReason,verificationStatus);
}



}

/// @nodoc
abstract mixin class _$AdminShelterDetailsCopyWith<$Res> implements $AdminShelterDetailsCopyWith<$Res> {
  factory _$AdminShelterDetailsCopyWith(_AdminShelterDetails value, $Res Function(_AdminShelterDetails) _then) = __$AdminShelterDetailsCopyWithImpl;
@override @useResult
$Res call({
 AdminShelterRequest request, String contactEmail, String phone, String address, String? postalCode, DateTime? reviewedAt, String? rejectionReason, RepresentativeVerificationStatus? verificationStatus
});


@override $AdminShelterRequestCopyWith<$Res> get request;

}
/// @nodoc
class __$AdminShelterDetailsCopyWithImpl<$Res>
    implements _$AdminShelterDetailsCopyWith<$Res> {
  __$AdminShelterDetailsCopyWithImpl(this._self, this._then);

  final _AdminShelterDetails _self;
  final $Res Function(_AdminShelterDetails) _then;

/// Create a copy of AdminShelterDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? request = null,Object? contactEmail = null,Object? phone = null,Object? address = null,Object? postalCode = freezed,Object? reviewedAt = freezed,Object? rejectionReason = freezed,Object? verificationStatus = freezed,}) {
  return _then(_AdminShelterDetails(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as AdminShelterRequest,contactEmail: null == contactEmail ? _self.contactEmail : contactEmail // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,verificationStatus: freezed == verificationStatus ? _self.verificationStatus : verificationStatus // ignore: cast_nullable_to_non_nullable
as RepresentativeVerificationStatus?,
  ));
}

/// Create a copy of AdminShelterDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminShelterRequestCopyWith<$Res> get request {
  
  return $AdminShelterRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}

// dart format on
