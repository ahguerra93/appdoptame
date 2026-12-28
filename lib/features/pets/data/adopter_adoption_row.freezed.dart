// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'adopter_adoption_row.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdopterAdoptionRow {

 String get id; String get petId; AdoptionStatus get status; DateTime get createdAt; String? get petName; DateTime? get approvedAt; DateTime? get reviewDueAt; DateTime? get closedAt;
/// Create a copy of AdopterAdoptionRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdopterAdoptionRowCopyWith<AdopterAdoptionRow> get copyWith => _$AdopterAdoptionRowCopyWithImpl<AdopterAdoptionRow>(this as AdopterAdoptionRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdopterAdoptionRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdopterAdoptionRow&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.petId, _this.petId) || other.petId == _this.petId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.petName, _this.petName) || other.petName == _this.petName)&&(identical(other.approvedAt, _this.approvedAt) || other.approvedAt == _this.approvedAt)&&(identical(other.reviewDueAt, _this.reviewDueAt) || other.reviewDueAt == _this.reviewDueAt)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt));
}


@override
int get hashCode {
  final _this = this as AdopterAdoptionRow;
  return Object.hash(runtimeType,_this.id,_this.petId,_this.status,_this.createdAt,_this.petName,_this.approvedAt,_this.reviewDueAt,_this.closedAt);
}

@override
String toString() {
  final _this = this as AdopterAdoptionRow;
  return 'AdopterAdoptionRow(id: ${_this.id}, petId: ${_this.petId}, status: ${_this.status}, createdAt: ${_this.createdAt}, petName: ${_this.petName}, approvedAt: ${_this.approvedAt}, reviewDueAt: ${_this.reviewDueAt}, closedAt: ${_this.closedAt})';
}


}

/// @nodoc
abstract mixin class $AdopterAdoptionRowCopyWith<$Res>  {
  factory $AdopterAdoptionRowCopyWith(AdopterAdoptionRow value, $Res Function(AdopterAdoptionRow) _then) = _$AdopterAdoptionRowCopyWithImpl;
@useResult
$Res call({
 String id, String petId, AdoptionStatus status, DateTime createdAt, String? petName, DateTime? approvedAt, DateTime? reviewDueAt, DateTime? closedAt
});




}
/// @nodoc
class _$AdopterAdoptionRowCopyWithImpl<$Res>
    implements $AdopterAdoptionRowCopyWith<$Res> {
  _$AdopterAdoptionRowCopyWithImpl(this._self, this._then);

  final AdopterAdoptionRow _self;
  final $Res Function(AdopterAdoptionRow) _then;

/// Create a copy of AdopterAdoptionRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? petId = null,Object? status = null,Object? createdAt = null,Object? petName = freezed,Object? approvedAt = freezed,Object? reviewDueAt = freezed,Object? closedAt = freezed,}) {
  return _then(AdopterAdoptionRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdoptionStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,petName: freezed == petName ? _self.petName : petName // ignore: cast_nullable_to_non_nullable
as String?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewDueAt: freezed == reviewDueAt ? _self.reviewDueAt : reviewDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdopterAdoptionRow].
extension AdopterAdoptionRowPatterns on AdopterAdoptionRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdopterAdoptionRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdopterAdoptionRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdopterAdoptionRow value)  $default,){
final _that = this;
switch (_that) {
case _AdopterAdoptionRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdopterAdoptionRow value)?  $default,){
final _that = this;
switch (_that) {
case _AdopterAdoptionRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String petId,  AdoptionStatus status,  DateTime createdAt,  String? petName,  DateTime? approvedAt,  DateTime? reviewDueAt,  DateTime? closedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdopterAdoptionRow() when $default != null:
return $default(_that.id,_that.petId,_that.status,_that.createdAt,_that.petName,_that.approvedAt,_that.reviewDueAt,_that.closedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String petId,  AdoptionStatus status,  DateTime createdAt,  String? petName,  DateTime? approvedAt,  DateTime? reviewDueAt,  DateTime? closedAt)  $default,) {final _that = this;
switch (_that) {
case _AdopterAdoptionRow():
return $default(_that.id,_that.petId,_that.status,_that.createdAt,_that.petName,_that.approvedAt,_that.reviewDueAt,_that.closedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String petId,  AdoptionStatus status,  DateTime createdAt,  String? petName,  DateTime? approvedAt,  DateTime? reviewDueAt,  DateTime? closedAt)?  $default,) {final _that = this;
switch (_that) {
case _AdopterAdoptionRow() when $default != null:
return $default(_that.id,_that.petId,_that.status,_that.createdAt,_that.petName,_that.approvedAt,_that.reviewDueAt,_that.closedAt);case _:
  return null;

}
}

}

/// @nodoc


class _AdopterAdoptionRow extends AdopterAdoptionRow {
  const _AdopterAdoptionRow({required this.id, required this.petId, required this.status, required this.createdAt, this.petName, this.approvedAt, this.reviewDueAt, this.closedAt}): super._();
  

@override final  String id;
@override final  String petId;
@override final  AdoptionStatus status;
@override final  DateTime createdAt;
@override final  String? petName;
@override final  DateTime? approvedAt;
@override final  DateTime? reviewDueAt;
@override final  DateTime? closedAt;

/// Create a copy of AdopterAdoptionRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdopterAdoptionRowCopyWith<_AdopterAdoptionRow> get copyWith => __$AdopterAdoptionRowCopyWithImpl<_AdopterAdoptionRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdopterAdoptionRow&&(identical(other.id, id) || other.id == id)&&(identical(other.petId, petId) || other.petId == petId)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.petName, petName) || other.petName == petName)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.reviewDueAt, reviewDueAt) || other.reviewDueAt == reviewDueAt)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,petId,status,createdAt,petName,approvedAt,reviewDueAt,closedAt);
}

@override
String toString() {
    return 'AdopterAdoptionRow(id: $id, petId: $petId, status: $status, createdAt: $createdAt, petName: $petName, approvedAt: $approvedAt, reviewDueAt: $reviewDueAt, closedAt: $closedAt)';
}


}

/// @nodoc
abstract mixin class _$AdopterAdoptionRowCopyWith<$Res> implements $AdopterAdoptionRowCopyWith<$Res> {
  factory _$AdopterAdoptionRowCopyWith(_AdopterAdoptionRow value, $Res Function(_AdopterAdoptionRow) _then) = __$AdopterAdoptionRowCopyWithImpl;
@override @useResult
$Res call({
 String id, String petId, AdoptionStatus status, DateTime createdAt, String? petName, DateTime? approvedAt, DateTime? reviewDueAt, DateTime? closedAt
});




}
/// @nodoc
class __$AdopterAdoptionRowCopyWithImpl<$Res>
    implements _$AdopterAdoptionRowCopyWith<$Res> {
  __$AdopterAdoptionRowCopyWithImpl(this._self, this._then);

  final _AdopterAdoptionRow _self;
  final $Res Function(_AdopterAdoptionRow) _then;

/// Create a copy of AdopterAdoptionRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? petId = null,Object? status = null,Object? createdAt = null,Object? petName = freezed,Object? approvedAt = freezed,Object? reviewDueAt = freezed,Object? closedAt = freezed,}) {
  return _then(_AdopterAdoptionRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdoptionStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,petName: freezed == petName ? _self.petName : petName // ignore: cast_nullable_to_non_nullable
as String?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewDueAt: freezed == reviewDueAt ? _self.reviewDueAt : reviewDueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
