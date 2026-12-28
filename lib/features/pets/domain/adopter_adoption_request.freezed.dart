// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'adopter_adoption_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdopterAdoptionRequest {

 String get id; String get petId; AdoptionStatus get status; DateTime get createdAt; String? get petName; Uri? get coverPhotoUrl; DateTime? get coverPhotoExpiresAt; DateTime? get approvedAt; DateTime? get reviewDueAt; DateTime? get closedAt;
/// Create a copy of AdopterAdoptionRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdopterAdoptionRequestCopyWith<AdopterAdoptionRequest> get copyWith => _$AdopterAdoptionRequestCopyWithImpl<AdopterAdoptionRequest>(this as AdopterAdoptionRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdopterAdoptionRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdopterAdoptionRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.petId, _this.petId) || other.petId == _this.petId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.petName, _this.petName) || other.petName == _this.petName)&&(identical(other.coverPhotoUrl, _this.coverPhotoUrl) || other.coverPhotoUrl == _this.coverPhotoUrl)&&(identical(other.coverPhotoExpiresAt, _this.coverPhotoExpiresAt) || other.coverPhotoExpiresAt == _this.coverPhotoExpiresAt)&&(identical(other.approvedAt, _this.approvedAt) || other.approvedAt == _this.approvedAt)&&(identical(other.reviewDueAt, _this.reviewDueAt) || other.reviewDueAt == _this.reviewDueAt)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt));
}


@override
int get hashCode {
  final _this = this as AdopterAdoptionRequest;
  return Object.hash(runtimeType,_this.id,_this.petId,_this.status,_this.createdAt,_this.petName,_this.coverPhotoUrl,_this.coverPhotoExpiresAt,_this.approvedAt,_this.reviewDueAt,_this.closedAt);
}

@override
String toString() {
  final _this = this as AdopterAdoptionRequest;
  return 'AdopterAdoptionRequest(id: ${_this.id}, petId: ${_this.petId}, status: ${_this.status}, createdAt: ${_this.createdAt}, petName: ${_this.petName}, coverPhotoUrl: ${_this.coverPhotoUrl}, coverPhotoExpiresAt: ${_this.coverPhotoExpiresAt}, approvedAt: ${_this.approvedAt}, reviewDueAt: ${_this.reviewDueAt}, closedAt: ${_this.closedAt})';
}


}

/// @nodoc
abstract mixin class $AdopterAdoptionRequestCopyWith<$Res>  {
  factory $AdopterAdoptionRequestCopyWith(AdopterAdoptionRequest value, $Res Function(AdopterAdoptionRequest) _then) = _$AdopterAdoptionRequestCopyWithImpl;
@useResult
$Res call({
 String id, String petId, AdoptionStatus status, DateTime createdAt, String? petName, Uri? coverPhotoUrl, DateTime? coverPhotoExpiresAt, DateTime? approvedAt, DateTime? reviewDueAt, DateTime? closedAt
});




}
/// @nodoc
class _$AdopterAdoptionRequestCopyWithImpl<$Res>
    implements $AdopterAdoptionRequestCopyWith<$Res> {
  _$AdopterAdoptionRequestCopyWithImpl(this._self, this._then);

  final AdopterAdoptionRequest _self;
  final $Res Function(AdopterAdoptionRequest) _then;

/// Create a copy of AdopterAdoptionRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? petId = null,Object? status = null,Object? createdAt = null,Object? petName = freezed,Object? coverPhotoUrl = freezed,Object? coverPhotoExpiresAt = freezed,Object? approvedAt = freezed,Object? reviewDueAt = freezed,Object? closedAt = freezed,}) {
  return _then(AdopterAdoptionRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdoptionStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,petName: freezed == petName ? _self.petName : petName // ignore: cast_nullable_to_non_nullable
as String?,coverPhotoUrl: freezed == coverPhotoUrl ? _self.coverPhotoUrl : coverPhotoUrl // ignore: cast_nullable_to_non_nullable
as Uri?,coverPhotoExpiresAt: freezed == coverPhotoExpiresAt ? _self.coverPhotoExpiresAt : coverPhotoExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewDueAt: freezed == reviewDueAt ? _self.reviewDueAt : reviewDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdopterAdoptionRequest].
extension AdopterAdoptionRequestPatterns on AdopterAdoptionRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdopterAdoptionRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdopterAdoptionRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdopterAdoptionRequest value)  $default,){
final _that = this;
switch (_that) {
case _AdopterAdoptionRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdopterAdoptionRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AdopterAdoptionRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String petId,  AdoptionStatus status,  DateTime createdAt,  String? petName,  Uri? coverPhotoUrl,  DateTime? coverPhotoExpiresAt,  DateTime? approvedAt,  DateTime? reviewDueAt,  DateTime? closedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdopterAdoptionRequest() when $default != null:
return $default(_that.id,_that.petId,_that.status,_that.createdAt,_that.petName,_that.coverPhotoUrl,_that.coverPhotoExpiresAt,_that.approvedAt,_that.reviewDueAt,_that.closedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String petId,  AdoptionStatus status,  DateTime createdAt,  String? petName,  Uri? coverPhotoUrl,  DateTime? coverPhotoExpiresAt,  DateTime? approvedAt,  DateTime? reviewDueAt,  DateTime? closedAt)  $default,) {final _that = this;
switch (_that) {
case _AdopterAdoptionRequest():
return $default(_that.id,_that.petId,_that.status,_that.createdAt,_that.petName,_that.coverPhotoUrl,_that.coverPhotoExpiresAt,_that.approvedAt,_that.reviewDueAt,_that.closedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String petId,  AdoptionStatus status,  DateTime createdAt,  String? petName,  Uri? coverPhotoUrl,  DateTime? coverPhotoExpiresAt,  DateTime? approvedAt,  DateTime? reviewDueAt,  DateTime? closedAt)?  $default,) {final _that = this;
switch (_that) {
case _AdopterAdoptionRequest() when $default != null:
return $default(_that.id,_that.petId,_that.status,_that.createdAt,_that.petName,_that.coverPhotoUrl,_that.coverPhotoExpiresAt,_that.approvedAt,_that.reviewDueAt,_that.closedAt);case _:
  return null;

}
}

}

/// @nodoc


class _AdopterAdoptionRequest implements AdopterAdoptionRequest {
  const _AdopterAdoptionRequest({required this.id, required this.petId, required this.status, required this.createdAt, this.petName, this.coverPhotoUrl, this.coverPhotoExpiresAt, this.approvedAt, this.reviewDueAt, this.closedAt});
  

@override final  String id;
@override final  String petId;
@override final  AdoptionStatus status;
@override final  DateTime createdAt;
@override final  String? petName;
@override final  Uri? coverPhotoUrl;
@override final  DateTime? coverPhotoExpiresAt;
@override final  DateTime? approvedAt;
@override final  DateTime? reviewDueAt;
@override final  DateTime? closedAt;

/// Create a copy of AdopterAdoptionRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdopterAdoptionRequestCopyWith<_AdopterAdoptionRequest> get copyWith => __$AdopterAdoptionRequestCopyWithImpl<_AdopterAdoptionRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdopterAdoptionRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.petId, petId) || other.petId == petId)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.petName, petName) || other.petName == petName)&&(identical(other.coverPhotoUrl, coverPhotoUrl) || other.coverPhotoUrl == coverPhotoUrl)&&(identical(other.coverPhotoExpiresAt, coverPhotoExpiresAt) || other.coverPhotoExpiresAt == coverPhotoExpiresAt)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.reviewDueAt, reviewDueAt) || other.reviewDueAt == reviewDueAt)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,petId,status,createdAt,petName,coverPhotoUrl,coverPhotoExpiresAt,approvedAt,reviewDueAt,closedAt);
}

@override
String toString() {
    return 'AdopterAdoptionRequest(id: $id, petId: $petId, status: $status, createdAt: $createdAt, petName: $petName, coverPhotoUrl: $coverPhotoUrl, coverPhotoExpiresAt: $coverPhotoExpiresAt, approvedAt: $approvedAt, reviewDueAt: $reviewDueAt, closedAt: $closedAt)';
}


}

/// @nodoc
abstract mixin class _$AdopterAdoptionRequestCopyWith<$Res> implements $AdopterAdoptionRequestCopyWith<$Res> {
  factory _$AdopterAdoptionRequestCopyWith(_AdopterAdoptionRequest value, $Res Function(_AdopterAdoptionRequest) _then) = __$AdopterAdoptionRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String petId, AdoptionStatus status, DateTime createdAt, String? petName, Uri? coverPhotoUrl, DateTime? coverPhotoExpiresAt, DateTime? approvedAt, DateTime? reviewDueAt, DateTime? closedAt
});




}
/// @nodoc
class __$AdopterAdoptionRequestCopyWithImpl<$Res>
    implements _$AdopterAdoptionRequestCopyWith<$Res> {
  __$AdopterAdoptionRequestCopyWithImpl(this._self, this._then);

  final _AdopterAdoptionRequest _self;
  final $Res Function(_AdopterAdoptionRequest) _then;

/// Create a copy of AdopterAdoptionRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? petId = null,Object? status = null,Object? createdAt = null,Object? petName = freezed,Object? coverPhotoUrl = freezed,Object? coverPhotoExpiresAt = freezed,Object? approvedAt = freezed,Object? reviewDueAt = freezed,Object? closedAt = freezed,}) {
  return _then(_AdopterAdoptionRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdoptionStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,petName: freezed == petName ? _self.petName : petName // ignore: cast_nullable_to_non_nullable
as String?,coverPhotoUrl: freezed == coverPhotoUrl ? _self.coverPhotoUrl : coverPhotoUrl // ignore: cast_nullable_to_non_nullable
as Uri?,coverPhotoExpiresAt: freezed == coverPhotoExpiresAt ? _self.coverPhotoExpiresAt : coverPhotoExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewDueAt: freezed == reviewDueAt ? _self.reviewDueAt : reviewDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$AdopterAdoptionPage {

 List<AdopterAdoptionRequest> get entries; bool get hasMore;
/// Create a copy of AdopterAdoptionPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdopterAdoptionPageCopyWith<AdopterAdoptionPage> get copyWith => _$AdopterAdoptionPageCopyWithImpl<AdopterAdoptionPage>(this as AdopterAdoptionPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdopterAdoptionPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdopterAdoptionPage&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore));
}


@override
int get hashCode {
  final _this = this as AdopterAdoptionPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.entries),_this.hasMore);
}

@override
String toString() {
  final _this = this as AdopterAdoptionPage;
  return 'AdopterAdoptionPage(entries: ${_this.entries}, hasMore: ${_this.hasMore})';
}


}

/// @nodoc
abstract mixin class $AdopterAdoptionPageCopyWith<$Res>  {
  factory $AdopterAdoptionPageCopyWith(AdopterAdoptionPage value, $Res Function(AdopterAdoptionPage) _then) = _$AdopterAdoptionPageCopyWithImpl;
@useResult
$Res call({
 List<AdopterAdoptionRequest> entries, bool hasMore
});




}
/// @nodoc
class _$AdopterAdoptionPageCopyWithImpl<$Res>
    implements $AdopterAdoptionPageCopyWith<$Res> {
  _$AdopterAdoptionPageCopyWithImpl(this._self, this._then);

  final AdopterAdoptionPage _self;
  final $Res Function(AdopterAdoptionPage) _then;

/// Create a copy of AdopterAdoptionPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,Object? hasMore = null,}) {
  return _then(AdopterAdoptionPage(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<AdopterAdoptionRequest>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AdopterAdoptionPage].
extension AdopterAdoptionPagePatterns on AdopterAdoptionPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdopterAdoptionPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdopterAdoptionPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdopterAdoptionPage value)  $default,){
final _that = this;
switch (_that) {
case _AdopterAdoptionPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdopterAdoptionPage value)?  $default,){
final _that = this;
switch (_that) {
case _AdopterAdoptionPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AdopterAdoptionRequest> entries,  bool hasMore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdopterAdoptionPage() when $default != null:
return $default(_that.entries,_that.hasMore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AdopterAdoptionRequest> entries,  bool hasMore)  $default,) {final _that = this;
switch (_that) {
case _AdopterAdoptionPage():
return $default(_that.entries,_that.hasMore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AdopterAdoptionRequest> entries,  bool hasMore)?  $default,) {final _that = this;
switch (_that) {
case _AdopterAdoptionPage() when $default != null:
return $default(_that.entries,_that.hasMore);case _:
  return null;

}
}

}

/// @nodoc


class _AdopterAdoptionPage implements AdopterAdoptionPage {
  const _AdopterAdoptionPage({required  List<AdopterAdoptionRequest> entries, required this.hasMore}): _entries = entries;
  

 final  List<AdopterAdoptionRequest> _entries;
@override List<AdopterAdoptionRequest> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

@override final  bool hasMore;

/// Create a copy of AdopterAdoptionPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdopterAdoptionPageCopyWith<_AdopterAdoptionPage> get copyWith => __$AdopterAdoptionPageCopyWithImpl<_AdopterAdoptionPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdopterAdoptionPage&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),hasMore);
}

@override
String toString() {
    return 'AdopterAdoptionPage(entries: $entries, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class _$AdopterAdoptionPageCopyWith<$Res> implements $AdopterAdoptionPageCopyWith<$Res> {
  factory _$AdopterAdoptionPageCopyWith(_AdopterAdoptionPage value, $Res Function(_AdopterAdoptionPage) _then) = __$AdopterAdoptionPageCopyWithImpl;
@override @useResult
$Res call({
 List<AdopterAdoptionRequest> entries, bool hasMore
});




}
/// @nodoc
class __$AdopterAdoptionPageCopyWithImpl<$Res>
    implements _$AdopterAdoptionPageCopyWith<$Res> {
  __$AdopterAdoptionPageCopyWithImpl(this._self, this._then);

  final _AdopterAdoptionPage _self;
  final $Res Function(_AdopterAdoptionPage) _then;

/// Create a copy of AdopterAdoptionPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? hasMore = null,}) {
  return _then(_AdopterAdoptionPage(
entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<AdopterAdoptionRequest>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
