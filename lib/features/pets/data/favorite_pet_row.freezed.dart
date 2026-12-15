// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorite_pet_row.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FavoritePetRow {

 String get petId; DateTime get savedAt; CatalogPetRow? get pet; String? get coverPath;
/// Create a copy of FavoritePetRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoritePetRowCopyWith<FavoritePetRow> get copyWith => _$FavoritePetRowCopyWithImpl<FavoritePetRow>(this as FavoritePetRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FavoritePetRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritePetRow&&(identical(other.petId, _this.petId) || other.petId == _this.petId)&&(identical(other.savedAt, _this.savedAt) || other.savedAt == _this.savedAt)&&(identical(other.pet, _this.pet) || other.pet == _this.pet)&&(identical(other.coverPath, _this.coverPath) || other.coverPath == _this.coverPath));
}


@override
int get hashCode {
  final _this = this as FavoritePetRow;
  return Object.hash(runtimeType,_this.petId,_this.savedAt,_this.pet,_this.coverPath);
}

@override
String toString() {
  final _this = this as FavoritePetRow;
  return 'FavoritePetRow(petId: ${_this.petId}, savedAt: ${_this.savedAt}, pet: ${_this.pet}, coverPath: ${_this.coverPath})';
}


}

/// @nodoc
abstract mixin class $FavoritePetRowCopyWith<$Res>  {
  factory $FavoritePetRowCopyWith(FavoritePetRow value, $Res Function(FavoritePetRow) _then) = _$FavoritePetRowCopyWithImpl;
@useResult
$Res call({
 String petId, DateTime savedAt, CatalogPetRow? pet, String? coverPath
});


$CatalogPetRowCopyWith<$Res>? get pet;

}
/// @nodoc
class _$FavoritePetRowCopyWithImpl<$Res>
    implements $FavoritePetRowCopyWith<$Res> {
  _$FavoritePetRowCopyWithImpl(this._self, this._then);

  final FavoritePetRow _self;
  final $Res Function(FavoritePetRow) _then;

/// Create a copy of FavoritePetRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? petId = null,Object? savedAt = null,Object? pet = freezed,Object? coverPath = freezed,}) {
  return _then(FavoritePetRow(
petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,pet: freezed == pet ? _self.pet : pet // ignore: cast_nullable_to_non_nullable
as CatalogPetRow?,coverPath: freezed == coverPath ? _self.coverPath : coverPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of FavoritePetRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPetRowCopyWith<$Res>? get pet {
    if (_self.pet == null) {
    return null;
  }

  return $CatalogPetRowCopyWith<$Res>(_self.pet!, (value) {
    return _then(_self.copyWith(pet: value));
  });
}
}


/// Adds pattern-matching-related methods to [FavoritePetRow].
extension FavoritePetRowPatterns on FavoritePetRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoritePetRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoritePetRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoritePetRow value)  $default,){
final _that = this;
switch (_that) {
case _FavoritePetRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoritePetRow value)?  $default,){
final _that = this;
switch (_that) {
case _FavoritePetRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String petId,  DateTime savedAt,  CatalogPetRow? pet,  String? coverPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoritePetRow() when $default != null:
return $default(_that.petId,_that.savedAt,_that.pet,_that.coverPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String petId,  DateTime savedAt,  CatalogPetRow? pet,  String? coverPath)  $default,) {final _that = this;
switch (_that) {
case _FavoritePetRow():
return $default(_that.petId,_that.savedAt,_that.pet,_that.coverPath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String petId,  DateTime savedAt,  CatalogPetRow? pet,  String? coverPath)?  $default,) {final _that = this;
switch (_that) {
case _FavoritePetRow() when $default != null:
return $default(_that.petId,_that.savedAt,_that.pet,_that.coverPath);case _:
  return null;

}
}

}

/// @nodoc


class _FavoritePetRow extends FavoritePetRow {
  const _FavoritePetRow({required this.petId, required this.savedAt, this.pet, this.coverPath}): super._();
  

@override final  String petId;
@override final  DateTime savedAt;
@override final  CatalogPetRow? pet;
@override final  String? coverPath;

/// Create a copy of FavoritePetRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoritePetRowCopyWith<_FavoritePetRow> get copyWith => __$FavoritePetRowCopyWithImpl<_FavoritePetRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritePetRow&&(identical(other.petId, petId) || other.petId == petId)&&(identical(other.savedAt, savedAt) || other.savedAt == savedAt)&&(identical(other.pet, pet) || other.pet == pet)&&(identical(other.coverPath, coverPath) || other.coverPath == coverPath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,petId,savedAt,pet,coverPath);
}

@override
String toString() {
    return 'FavoritePetRow(petId: $petId, savedAt: $savedAt, pet: $pet, coverPath: $coverPath)';
}


}

/// @nodoc
abstract mixin class _$FavoritePetRowCopyWith<$Res> implements $FavoritePetRowCopyWith<$Res> {
  factory _$FavoritePetRowCopyWith(_FavoritePetRow value, $Res Function(_FavoritePetRow) _then) = __$FavoritePetRowCopyWithImpl;
@override @useResult
$Res call({
 String petId, DateTime savedAt, CatalogPetRow? pet, String? coverPath
});


@override $CatalogPetRowCopyWith<$Res>? get pet;

}
/// @nodoc
class __$FavoritePetRowCopyWithImpl<$Res>
    implements _$FavoritePetRowCopyWith<$Res> {
  __$FavoritePetRowCopyWithImpl(this._self, this._then);

  final _FavoritePetRow _self;
  final $Res Function(_FavoritePetRow) _then;

/// Create a copy of FavoritePetRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? petId = null,Object? savedAt = null,Object? pet = freezed,Object? coverPath = freezed,}) {
  return _then(_FavoritePetRow(
petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,pet: freezed == pet ? _self.pet : pet // ignore: cast_nullable_to_non_nullable
as CatalogPetRow?,coverPath: freezed == coverPath ? _self.coverPath : coverPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of FavoritePetRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPetRowCopyWith<$Res>? get pet {
    if (_self.pet == null) {
    return null;
  }

  return $CatalogPetRowCopyWith<$Res>(_self.pet!, (value) {
    return _then(_self.copyWith(pet: value));
  });
}
}

// dart format on
