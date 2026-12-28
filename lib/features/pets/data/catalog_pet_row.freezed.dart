// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_pet_row.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatalogPetRow {

 String get id; String get shelterId; String get name; String get ageGroup; bool get isFavorite; String? get sex; String? get size; String? get housing; String? get energy; String? get description; String? get publishedAt; List<String> get temperament; CatalogPetPhoto? get cover; bool? get goodWithPeople; bool? get goodWithChildren; bool? get goodWithOtherPets; bool? get sterilized; bool? get vaccinationsUpToDate; bool? get dewormed;
/// Create a copy of CatalogPetRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogPetRowCopyWith<CatalogPetRow> get copyWith => _$CatalogPetRowCopyWithImpl<CatalogPetRow>(this as CatalogPetRow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CatalogPetRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogPetRow&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.shelterId, _this.shelterId) || other.shelterId == _this.shelterId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.ageGroup, _this.ageGroup) || other.ageGroup == _this.ageGroup)&&(identical(other.isFavorite, _this.isFavorite) || other.isFavorite == _this.isFavorite)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.housing, _this.housing) || other.housing == _this.housing)&&(identical(other.energy, _this.energy) || other.energy == _this.energy)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&const DeepCollectionEquality().equals(other.temperament, _this.temperament)&&(identical(other.cover, _this.cover) || other.cover == _this.cover)&&(identical(other.goodWithPeople, _this.goodWithPeople) || other.goodWithPeople == _this.goodWithPeople)&&(identical(other.goodWithChildren, _this.goodWithChildren) || other.goodWithChildren == _this.goodWithChildren)&&(identical(other.goodWithOtherPets, _this.goodWithOtherPets) || other.goodWithOtherPets == _this.goodWithOtherPets)&&(identical(other.sterilized, _this.sterilized) || other.sterilized == _this.sterilized)&&(identical(other.vaccinationsUpToDate, _this.vaccinationsUpToDate) || other.vaccinationsUpToDate == _this.vaccinationsUpToDate)&&(identical(other.dewormed, _this.dewormed) || other.dewormed == _this.dewormed));
}


@override
int get hashCode {
  final _this = this as CatalogPetRow;
  return Object.hashAll([runtimeType,_this.id,_this.shelterId,_this.name,_this.ageGroup,_this.isFavorite,_this.sex,_this.size,_this.housing,_this.energy,_this.description,_this.publishedAt,const DeepCollectionEquality().hash(_this.temperament),_this.cover,_this.goodWithPeople,_this.goodWithChildren,_this.goodWithOtherPets,_this.sterilized,_this.vaccinationsUpToDate,_this.dewormed]);
}

@override
String toString() {
  final _this = this as CatalogPetRow;
  return 'CatalogPetRow(id: ${_this.id}, shelterId: ${_this.shelterId}, name: ${_this.name}, ageGroup: ${_this.ageGroup}, isFavorite: ${_this.isFavorite}, sex: ${_this.sex}, size: ${_this.size}, housing: ${_this.housing}, energy: ${_this.energy}, description: ${_this.description}, publishedAt: ${_this.publishedAt}, temperament: ${_this.temperament}, cover: ${_this.cover}, goodWithPeople: ${_this.goodWithPeople}, goodWithChildren: ${_this.goodWithChildren}, goodWithOtherPets: ${_this.goodWithOtherPets}, sterilized: ${_this.sterilized}, vaccinationsUpToDate: ${_this.vaccinationsUpToDate}, dewormed: ${_this.dewormed})';
}


}

/// @nodoc
abstract mixin class $CatalogPetRowCopyWith<$Res>  {
  factory $CatalogPetRowCopyWith(CatalogPetRow value, $Res Function(CatalogPetRow) _then) = _$CatalogPetRowCopyWithImpl;
@useResult
$Res call({
 String id, String shelterId, String name, String ageGroup, bool isFavorite, String? sex, String? size, String? housing, String? energy, String? description, String? publishedAt, List<String> temperament, CatalogPetPhoto? cover, bool? goodWithPeople, bool? goodWithChildren, bool? goodWithOtherPets, bool? sterilized, bool? vaccinationsUpToDate, bool? dewormed
});


$CatalogPetPhotoCopyWith<$Res>? get cover;

}
/// @nodoc
class _$CatalogPetRowCopyWithImpl<$Res>
    implements $CatalogPetRowCopyWith<$Res> {
  _$CatalogPetRowCopyWithImpl(this._self, this._then);

  final CatalogPetRow _self;
  final $Res Function(CatalogPetRow) _then;

/// Create a copy of CatalogPetRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? shelterId = null,Object? name = null,Object? ageGroup = null,Object? isFavorite = null,Object? sex = freezed,Object? size = freezed,Object? housing = freezed,Object? energy = freezed,Object? description = freezed,Object? publishedAt = freezed,Object? temperament = null,Object? cover = freezed,Object? goodWithPeople = freezed,Object? goodWithChildren = freezed,Object? goodWithOtherPets = freezed,Object? sterilized = freezed,Object? vaccinationsUpToDate = freezed,Object? dewormed = freezed,}) {
  return _then(CatalogPetRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shelterId: null == shelterId ? _self.shelterId : shelterId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ageGroup: null == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as String,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,housing: freezed == housing ? _self.housing : housing // ignore: cast_nullable_to_non_nullable
as String?,energy: freezed == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as String?,temperament: null == temperament ? _self.temperament : temperament // ignore: cast_nullable_to_non_nullable
as List<String>,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as CatalogPetPhoto?,goodWithPeople: freezed == goodWithPeople ? _self.goodWithPeople : goodWithPeople // ignore: cast_nullable_to_non_nullable
as bool?,goodWithChildren: freezed == goodWithChildren ? _self.goodWithChildren : goodWithChildren // ignore: cast_nullable_to_non_nullable
as bool?,goodWithOtherPets: freezed == goodWithOtherPets ? _self.goodWithOtherPets : goodWithOtherPets // ignore: cast_nullable_to_non_nullable
as bool?,sterilized: freezed == sterilized ? _self.sterilized : sterilized // ignore: cast_nullable_to_non_nullable
as bool?,vaccinationsUpToDate: freezed == vaccinationsUpToDate ? _self.vaccinationsUpToDate : vaccinationsUpToDate // ignore: cast_nullable_to_non_nullable
as bool?,dewormed: freezed == dewormed ? _self.dewormed : dewormed // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of CatalogPetRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPetPhotoCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $CatalogPetPhotoCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}
}


/// Adds pattern-matching-related methods to [CatalogPetRow].
extension CatalogPetRowPatterns on CatalogPetRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogPetRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogPetRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogPetRow value)  $default,){
final _that = this;
switch (_that) {
case _CatalogPetRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogPetRow value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogPetRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String shelterId,  String name,  String ageGroup,  bool isFavorite,  String? sex,  String? size,  String? housing,  String? energy,  String? description,  String? publishedAt,  List<String> temperament,  CatalogPetPhoto? cover,  bool? goodWithPeople,  bool? goodWithChildren,  bool? goodWithOtherPets,  bool? sterilized,  bool? vaccinationsUpToDate,  bool? dewormed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogPetRow() when $default != null:
return $default(_that.id,_that.shelterId,_that.name,_that.ageGroup,_that.isFavorite,_that.sex,_that.size,_that.housing,_that.energy,_that.description,_that.publishedAt,_that.temperament,_that.cover,_that.goodWithPeople,_that.goodWithChildren,_that.goodWithOtherPets,_that.sterilized,_that.vaccinationsUpToDate,_that.dewormed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String shelterId,  String name,  String ageGroup,  bool isFavorite,  String? sex,  String? size,  String? housing,  String? energy,  String? description,  String? publishedAt,  List<String> temperament,  CatalogPetPhoto? cover,  bool? goodWithPeople,  bool? goodWithChildren,  bool? goodWithOtherPets,  bool? sterilized,  bool? vaccinationsUpToDate,  bool? dewormed)  $default,) {final _that = this;
switch (_that) {
case _CatalogPetRow():
return $default(_that.id,_that.shelterId,_that.name,_that.ageGroup,_that.isFavorite,_that.sex,_that.size,_that.housing,_that.energy,_that.description,_that.publishedAt,_that.temperament,_that.cover,_that.goodWithPeople,_that.goodWithChildren,_that.goodWithOtherPets,_that.sterilized,_that.vaccinationsUpToDate,_that.dewormed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String shelterId,  String name,  String ageGroup,  bool isFavorite,  String? sex,  String? size,  String? housing,  String? energy,  String? description,  String? publishedAt,  List<String> temperament,  CatalogPetPhoto? cover,  bool? goodWithPeople,  bool? goodWithChildren,  bool? goodWithOtherPets,  bool? sterilized,  bool? vaccinationsUpToDate,  bool? dewormed)?  $default,) {final _that = this;
switch (_that) {
case _CatalogPetRow() when $default != null:
return $default(_that.id,_that.shelterId,_that.name,_that.ageGroup,_that.isFavorite,_that.sex,_that.size,_that.housing,_that.energy,_that.description,_that.publishedAt,_that.temperament,_that.cover,_that.goodWithPeople,_that.goodWithChildren,_that.goodWithOtherPets,_that.sterilized,_that.vaccinationsUpToDate,_that.dewormed);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogPetRow extends CatalogPetRow {
  const _CatalogPetRow({required this.id, required this.shelterId, required this.name, required this.ageGroup, this.isFavorite = false, this.sex, this.size, this.housing, this.energy, this.description, this.publishedAt,  List<String> temperament = const <String>[], this.cover, this.goodWithPeople, this.goodWithChildren, this.goodWithOtherPets, this.sterilized, this.vaccinationsUpToDate, this.dewormed}): _temperament = temperament,super._();
  

@override final  String id;
@override final  String shelterId;
@override final  String name;
@override final  String ageGroup;
@override@JsonKey() final  bool isFavorite;
@override final  String? sex;
@override final  String? size;
@override final  String? housing;
@override final  String? energy;
@override final  String? description;
@override final  String? publishedAt;
 final  List<String> _temperament;
@override@JsonKey() List<String> get temperament {
  if (_temperament is EqualUnmodifiableListView) return _temperament;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_temperament);
}

@override final  CatalogPetPhoto? cover;
@override final  bool? goodWithPeople;
@override final  bool? goodWithChildren;
@override final  bool? goodWithOtherPets;
@override final  bool? sterilized;
@override final  bool? vaccinationsUpToDate;
@override final  bool? dewormed;

/// Create a copy of CatalogPetRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogPetRowCopyWith<_CatalogPetRow> get copyWith => __$CatalogPetRowCopyWithImpl<_CatalogPetRow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogPetRow&&(identical(other.id, id) || other.id == id)&&(identical(other.shelterId, shelterId) || other.shelterId == shelterId)&&(identical(other.name, name) || other.name == name)&&(identical(other.ageGroup, ageGroup) || other.ageGroup == ageGroup)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.size, size) || other.size == size)&&(identical(other.housing, housing) || other.housing == housing)&&(identical(other.energy, energy) || other.energy == energy)&&(identical(other.description, description) || other.description == description)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&const DeepCollectionEquality().equals(other.temperament, _temperament)&&(identical(other.cover, cover) || other.cover == cover)&&(identical(other.goodWithPeople, goodWithPeople) || other.goodWithPeople == goodWithPeople)&&(identical(other.goodWithChildren, goodWithChildren) || other.goodWithChildren == goodWithChildren)&&(identical(other.goodWithOtherPets, goodWithOtherPets) || other.goodWithOtherPets == goodWithOtherPets)&&(identical(other.sterilized, sterilized) || other.sterilized == sterilized)&&(identical(other.vaccinationsUpToDate, vaccinationsUpToDate) || other.vaccinationsUpToDate == vaccinationsUpToDate)&&(identical(other.dewormed, dewormed) || other.dewormed == dewormed));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,shelterId,name,ageGroup,isFavorite,sex,size,housing,energy,description,publishedAt,const DeepCollectionEquality().hash(_temperament),cover,goodWithPeople,goodWithChildren,goodWithOtherPets,sterilized,vaccinationsUpToDate,dewormed]);
}

@override
String toString() {
    return 'CatalogPetRow(id: $id, shelterId: $shelterId, name: $name, ageGroup: $ageGroup, isFavorite: $isFavorite, sex: $sex, size: $size, housing: $housing, energy: $energy, description: $description, publishedAt: $publishedAt, temperament: $temperament, cover: $cover, goodWithPeople: $goodWithPeople, goodWithChildren: $goodWithChildren, goodWithOtherPets: $goodWithOtherPets, sterilized: $sterilized, vaccinationsUpToDate: $vaccinationsUpToDate, dewormed: $dewormed)';
}


}

/// @nodoc
abstract mixin class _$CatalogPetRowCopyWith<$Res> implements $CatalogPetRowCopyWith<$Res> {
  factory _$CatalogPetRowCopyWith(_CatalogPetRow value, $Res Function(_CatalogPetRow) _then) = __$CatalogPetRowCopyWithImpl;
@override @useResult
$Res call({
 String id, String shelterId, String name, String ageGroup, bool isFavorite, String? sex, String? size, String? housing, String? energy, String? description, String? publishedAt, List<String> temperament, CatalogPetPhoto? cover, bool? goodWithPeople, bool? goodWithChildren, bool? goodWithOtherPets, bool? sterilized, bool? vaccinationsUpToDate, bool? dewormed
});


@override $CatalogPetPhotoCopyWith<$Res>? get cover;

}
/// @nodoc
class __$CatalogPetRowCopyWithImpl<$Res>
    implements _$CatalogPetRowCopyWith<$Res> {
  __$CatalogPetRowCopyWithImpl(this._self, this._then);

  final _CatalogPetRow _self;
  final $Res Function(_CatalogPetRow) _then;

/// Create a copy of CatalogPetRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? shelterId = null,Object? name = null,Object? ageGroup = null,Object? isFavorite = null,Object? sex = freezed,Object? size = freezed,Object? housing = freezed,Object? energy = freezed,Object? description = freezed,Object? publishedAt = freezed,Object? temperament = null,Object? cover = freezed,Object? goodWithPeople = freezed,Object? goodWithChildren = freezed,Object? goodWithOtherPets = freezed,Object? sterilized = freezed,Object? vaccinationsUpToDate = freezed,Object? dewormed = freezed,}) {
  return _then(_CatalogPetRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shelterId: null == shelterId ? _self.shelterId : shelterId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ageGroup: null == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as String,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,housing: freezed == housing ? _self.housing : housing // ignore: cast_nullable_to_non_nullable
as String?,energy: freezed == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as String?,temperament: null == temperament ? _self._temperament : temperament // ignore: cast_nullable_to_non_nullable
as List<String>,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as CatalogPetPhoto?,goodWithPeople: freezed == goodWithPeople ? _self.goodWithPeople : goodWithPeople // ignore: cast_nullable_to_non_nullable
as bool?,goodWithChildren: freezed == goodWithChildren ? _self.goodWithChildren : goodWithChildren // ignore: cast_nullable_to_non_nullable
as bool?,goodWithOtherPets: freezed == goodWithOtherPets ? _self.goodWithOtherPets : goodWithOtherPets // ignore: cast_nullable_to_non_nullable
as bool?,sterilized: freezed == sterilized ? _self.sterilized : sterilized // ignore: cast_nullable_to_non_nullable
as bool?,vaccinationsUpToDate: freezed == vaccinationsUpToDate ? _self.vaccinationsUpToDate : vaccinationsUpToDate // ignore: cast_nullable_to_non_nullable
as bool?,dewormed: freezed == dewormed ? _self.dewormed : dewormed // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of CatalogPetRow
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPetPhotoCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $CatalogPetPhotoCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}
}

// dart format on
