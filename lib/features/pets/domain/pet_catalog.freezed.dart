// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pet_catalog.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatalogPetPhoto {

 Uri get url; DateTime get expiresAt;
/// Create a copy of CatalogPetPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogPetPhotoCopyWith<CatalogPetPhoto> get copyWith => _$CatalogPetPhotoCopyWithImpl<CatalogPetPhoto>(this as CatalogPetPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CatalogPetPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogPetPhoto&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}


@override
int get hashCode {
  final _this = this as CatalogPetPhoto;
  return Object.hash(runtimeType,_this.url,_this.expiresAt);
}

@override
String toString() {
  final _this = this as CatalogPetPhoto;
  return 'CatalogPetPhoto(url: ${_this.url}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $CatalogPetPhotoCopyWith<$Res>  {
  factory $CatalogPetPhotoCopyWith(CatalogPetPhoto value, $Res Function(CatalogPetPhoto) _then) = _$CatalogPetPhotoCopyWithImpl;
@useResult
$Res call({
 Uri url, DateTime expiresAt
});




}
/// @nodoc
class _$CatalogPetPhotoCopyWithImpl<$Res>
    implements $CatalogPetPhotoCopyWith<$Res> {
  _$CatalogPetPhotoCopyWithImpl(this._self, this._then);

  final CatalogPetPhoto _self;
  final $Res Function(CatalogPetPhoto) _then;

/// Create a copy of CatalogPetPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? expiresAt = null,}) {
  return _then(CatalogPetPhoto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogPetPhoto].
extension CatalogPetPhotoPatterns on CatalogPetPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogPetPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogPetPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogPetPhoto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogPetPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogPetPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogPetPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Uri url,  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogPetPhoto() when $default != null:
return $default(_that.url,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Uri url,  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _CatalogPetPhoto():
return $default(_that.url,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Uri url,  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _CatalogPetPhoto() when $default != null:
return $default(_that.url,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogPetPhoto implements CatalogPetPhoto {
  const _CatalogPetPhoto({required this.url, required this.expiresAt});
  

@override final  Uri url;
@override final  DateTime expiresAt;

/// Create a copy of CatalogPetPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogPetPhotoCopyWith<_CatalogPetPhoto> get copyWith => __$CatalogPetPhotoCopyWithImpl<_CatalogPetPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogPetPhoto&&(identical(other.url, url) || other.url == url)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url,expiresAt);
}

@override
String toString() {
    return 'CatalogPetPhoto(url: $url, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$CatalogPetPhotoCopyWith<$Res> implements $CatalogPetPhotoCopyWith<$Res> {
  factory _$CatalogPetPhotoCopyWith(_CatalogPetPhoto value, $Res Function(_CatalogPetPhoto) _then) = __$CatalogPetPhotoCopyWithImpl;
@override @useResult
$Res call({
 Uri url, DateTime expiresAt
});




}
/// @nodoc
class __$CatalogPetPhotoCopyWithImpl<$Res>
    implements _$CatalogPetPhotoCopyWith<$Res> {
  __$CatalogPetPhotoCopyWithImpl(this._self, this._then);

  final _CatalogPetPhoto _self;
  final $Res Function(_CatalogPetPhoto) _then;

/// Create a copy of CatalogPetPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? expiresAt = null,}) {
  return _then(_CatalogPetPhoto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$CatalogPet {

 String get id; String get shelterId; String get name; PetAge get age; bool get isFavorite; PetSex? get sex; CatalogPetSize? get size; PetHousing? get housing; PetEnergy? get energy; String? get description; DateTime? get publishedAt; CatalogPetPhoto? get cover; List<PetTemperament> get temperament; bool? get goodWithPeople; bool? get goodWithChildren; bool? get goodWithOtherPets; bool? get sterilized; bool? get vaccinationsUpToDate; bool? get dewormed;
/// Create a copy of CatalogPet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogPetCopyWith<CatalogPet> get copyWith => _$CatalogPetCopyWithImpl<CatalogPet>(this as CatalogPet, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CatalogPet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogPet&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.shelterId, _this.shelterId) || other.shelterId == _this.shelterId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.isFavorite, _this.isFavorite) || other.isFavorite == _this.isFavorite)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.housing, _this.housing) || other.housing == _this.housing)&&(identical(other.energy, _this.energy) || other.energy == _this.energy)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.cover, _this.cover) || other.cover == _this.cover)&&const DeepCollectionEquality().equals(other.temperament, _this.temperament)&&(identical(other.goodWithPeople, _this.goodWithPeople) || other.goodWithPeople == _this.goodWithPeople)&&(identical(other.goodWithChildren, _this.goodWithChildren) || other.goodWithChildren == _this.goodWithChildren)&&(identical(other.goodWithOtherPets, _this.goodWithOtherPets) || other.goodWithOtherPets == _this.goodWithOtherPets)&&(identical(other.sterilized, _this.sterilized) || other.sterilized == _this.sterilized)&&(identical(other.vaccinationsUpToDate, _this.vaccinationsUpToDate) || other.vaccinationsUpToDate == _this.vaccinationsUpToDate)&&(identical(other.dewormed, _this.dewormed) || other.dewormed == _this.dewormed));
}


@override
int get hashCode {
  final _this = this as CatalogPet;
  return Object.hashAll([runtimeType,_this.id,_this.shelterId,_this.name,_this.age,_this.isFavorite,_this.sex,_this.size,_this.housing,_this.energy,_this.description,_this.publishedAt,_this.cover,const DeepCollectionEquality().hash(_this.temperament),_this.goodWithPeople,_this.goodWithChildren,_this.goodWithOtherPets,_this.sterilized,_this.vaccinationsUpToDate,_this.dewormed]);
}

@override
String toString() {
  final _this = this as CatalogPet;
  return 'CatalogPet(id: ${_this.id}, shelterId: ${_this.shelterId}, name: ${_this.name}, age: ${_this.age}, isFavorite: ${_this.isFavorite}, sex: ${_this.sex}, size: ${_this.size}, housing: ${_this.housing}, energy: ${_this.energy}, description: ${_this.description}, publishedAt: ${_this.publishedAt}, cover: ${_this.cover}, temperament: ${_this.temperament}, goodWithPeople: ${_this.goodWithPeople}, goodWithChildren: ${_this.goodWithChildren}, goodWithOtherPets: ${_this.goodWithOtherPets}, sterilized: ${_this.sterilized}, vaccinationsUpToDate: ${_this.vaccinationsUpToDate}, dewormed: ${_this.dewormed})';
}


}

/// @nodoc
abstract mixin class $CatalogPetCopyWith<$Res>  {
  factory $CatalogPetCopyWith(CatalogPet value, $Res Function(CatalogPet) _then) = _$CatalogPetCopyWithImpl;
@useResult
$Res call({
 String id, String shelterId, String name, PetAge age, bool isFavorite, PetSex? sex, CatalogPetSize? size, PetHousing? housing, PetEnergy? energy, String? description, DateTime? publishedAt, CatalogPetPhoto? cover, List<PetTemperament> temperament, bool? goodWithPeople, bool? goodWithChildren, bool? goodWithOtherPets, bool? sterilized, bool? vaccinationsUpToDate, bool? dewormed
});


$CatalogPetPhotoCopyWith<$Res>? get cover;

}
/// @nodoc
class _$CatalogPetCopyWithImpl<$Res>
    implements $CatalogPetCopyWith<$Res> {
  _$CatalogPetCopyWithImpl(this._self, this._then);

  final CatalogPet _self;
  final $Res Function(CatalogPet) _then;

/// Create a copy of CatalogPet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? shelterId = null,Object? name = null,Object? age = null,Object? isFavorite = null,Object? sex = freezed,Object? size = freezed,Object? housing = freezed,Object? energy = freezed,Object? description = freezed,Object? publishedAt = freezed,Object? cover = freezed,Object? temperament = null,Object? goodWithPeople = freezed,Object? goodWithChildren = freezed,Object? goodWithOtherPets = freezed,Object? sterilized = freezed,Object? vaccinationsUpToDate = freezed,Object? dewormed = freezed,}) {
  return _then(CatalogPet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shelterId: null == shelterId ? _self.shelterId : shelterId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as PetAge,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as PetSex?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as CatalogPetSize?,housing: freezed == housing ? _self.housing : housing // ignore: cast_nullable_to_non_nullable
as PetHousing?,energy: freezed == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as PetEnergy?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as CatalogPetPhoto?,temperament: null == temperament ? _self.temperament : temperament // ignore: cast_nullable_to_non_nullable
as List<PetTemperament>,goodWithPeople: freezed == goodWithPeople ? _self.goodWithPeople : goodWithPeople // ignore: cast_nullable_to_non_nullable
as bool?,goodWithChildren: freezed == goodWithChildren ? _self.goodWithChildren : goodWithChildren // ignore: cast_nullable_to_non_nullable
as bool?,goodWithOtherPets: freezed == goodWithOtherPets ? _self.goodWithOtherPets : goodWithOtherPets // ignore: cast_nullable_to_non_nullable
as bool?,sterilized: freezed == sterilized ? _self.sterilized : sterilized // ignore: cast_nullable_to_non_nullable
as bool?,vaccinationsUpToDate: freezed == vaccinationsUpToDate ? _self.vaccinationsUpToDate : vaccinationsUpToDate // ignore: cast_nullable_to_non_nullable
as bool?,dewormed: freezed == dewormed ? _self.dewormed : dewormed // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of CatalogPet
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


/// Adds pattern-matching-related methods to [CatalogPet].
extension CatalogPetPatterns on CatalogPet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogPet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogPet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogPet value)  $default,){
final _that = this;
switch (_that) {
case _CatalogPet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogPet value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogPet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String shelterId,  String name,  PetAge age,  bool isFavorite,  PetSex? sex,  CatalogPetSize? size,  PetHousing? housing,  PetEnergy? energy,  String? description,  DateTime? publishedAt,  CatalogPetPhoto? cover,  List<PetTemperament> temperament,  bool? goodWithPeople,  bool? goodWithChildren,  bool? goodWithOtherPets,  bool? sterilized,  bool? vaccinationsUpToDate,  bool? dewormed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogPet() when $default != null:
return $default(_that.id,_that.shelterId,_that.name,_that.age,_that.isFavorite,_that.sex,_that.size,_that.housing,_that.energy,_that.description,_that.publishedAt,_that.cover,_that.temperament,_that.goodWithPeople,_that.goodWithChildren,_that.goodWithOtherPets,_that.sterilized,_that.vaccinationsUpToDate,_that.dewormed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String shelterId,  String name,  PetAge age,  bool isFavorite,  PetSex? sex,  CatalogPetSize? size,  PetHousing? housing,  PetEnergy? energy,  String? description,  DateTime? publishedAt,  CatalogPetPhoto? cover,  List<PetTemperament> temperament,  bool? goodWithPeople,  bool? goodWithChildren,  bool? goodWithOtherPets,  bool? sterilized,  bool? vaccinationsUpToDate,  bool? dewormed)  $default,) {final _that = this;
switch (_that) {
case _CatalogPet():
return $default(_that.id,_that.shelterId,_that.name,_that.age,_that.isFavorite,_that.sex,_that.size,_that.housing,_that.energy,_that.description,_that.publishedAt,_that.cover,_that.temperament,_that.goodWithPeople,_that.goodWithChildren,_that.goodWithOtherPets,_that.sterilized,_that.vaccinationsUpToDate,_that.dewormed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String shelterId,  String name,  PetAge age,  bool isFavorite,  PetSex? sex,  CatalogPetSize? size,  PetHousing? housing,  PetEnergy? energy,  String? description,  DateTime? publishedAt,  CatalogPetPhoto? cover,  List<PetTemperament> temperament,  bool? goodWithPeople,  bool? goodWithChildren,  bool? goodWithOtherPets,  bool? sterilized,  bool? vaccinationsUpToDate,  bool? dewormed)?  $default,) {final _that = this;
switch (_that) {
case _CatalogPet() when $default != null:
return $default(_that.id,_that.shelterId,_that.name,_that.age,_that.isFavorite,_that.sex,_that.size,_that.housing,_that.energy,_that.description,_that.publishedAt,_that.cover,_that.temperament,_that.goodWithPeople,_that.goodWithChildren,_that.goodWithOtherPets,_that.sterilized,_that.vaccinationsUpToDate,_that.dewormed);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogPet implements CatalogPet {
  const _CatalogPet({required this.id, required this.shelterId, required this.name, required this.age, this.isFavorite = false, this.sex, this.size, this.housing, this.energy, this.description, this.publishedAt, this.cover,  List<PetTemperament> temperament = const <PetTemperament>[], this.goodWithPeople, this.goodWithChildren, this.goodWithOtherPets, this.sterilized, this.vaccinationsUpToDate, this.dewormed}): _temperament = temperament;
  

@override final  String id;
@override final  String shelterId;
@override final  String name;
@override final  PetAge age;
@override@JsonKey() final  bool isFavorite;
@override final  PetSex? sex;
@override final  CatalogPetSize? size;
@override final  PetHousing? housing;
@override final  PetEnergy? energy;
@override final  String? description;
@override final  DateTime? publishedAt;
@override final  CatalogPetPhoto? cover;
 final  List<PetTemperament> _temperament;
@override@JsonKey() List<PetTemperament> get temperament {
  if (_temperament is EqualUnmodifiableListView) return _temperament;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_temperament);
}

@override final  bool? goodWithPeople;
@override final  bool? goodWithChildren;
@override final  bool? goodWithOtherPets;
@override final  bool? sterilized;
@override final  bool? vaccinationsUpToDate;
@override final  bool? dewormed;

/// Create a copy of CatalogPet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogPetCopyWith<_CatalogPet> get copyWith => __$CatalogPetCopyWithImpl<_CatalogPet>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogPet&&(identical(other.id, id) || other.id == id)&&(identical(other.shelterId, shelterId) || other.shelterId == shelterId)&&(identical(other.name, name) || other.name == name)&&(identical(other.age, age) || other.age == age)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.size, size) || other.size == size)&&(identical(other.housing, housing) || other.housing == housing)&&(identical(other.energy, energy) || other.energy == energy)&&(identical(other.description, description) || other.description == description)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.cover, cover) || other.cover == cover)&&const DeepCollectionEquality().equals(other.temperament, _temperament)&&(identical(other.goodWithPeople, goodWithPeople) || other.goodWithPeople == goodWithPeople)&&(identical(other.goodWithChildren, goodWithChildren) || other.goodWithChildren == goodWithChildren)&&(identical(other.goodWithOtherPets, goodWithOtherPets) || other.goodWithOtherPets == goodWithOtherPets)&&(identical(other.sterilized, sterilized) || other.sterilized == sterilized)&&(identical(other.vaccinationsUpToDate, vaccinationsUpToDate) || other.vaccinationsUpToDate == vaccinationsUpToDate)&&(identical(other.dewormed, dewormed) || other.dewormed == dewormed));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,shelterId,name,age,isFavorite,sex,size,housing,energy,description,publishedAt,cover,const DeepCollectionEquality().hash(_temperament),goodWithPeople,goodWithChildren,goodWithOtherPets,sterilized,vaccinationsUpToDate,dewormed]);
}

@override
String toString() {
    return 'CatalogPet(id: $id, shelterId: $shelterId, name: $name, age: $age, isFavorite: $isFavorite, sex: $sex, size: $size, housing: $housing, energy: $energy, description: $description, publishedAt: $publishedAt, cover: $cover, temperament: $temperament, goodWithPeople: $goodWithPeople, goodWithChildren: $goodWithChildren, goodWithOtherPets: $goodWithOtherPets, sterilized: $sterilized, vaccinationsUpToDate: $vaccinationsUpToDate, dewormed: $dewormed)';
}


}

/// @nodoc
abstract mixin class _$CatalogPetCopyWith<$Res> implements $CatalogPetCopyWith<$Res> {
  factory _$CatalogPetCopyWith(_CatalogPet value, $Res Function(_CatalogPet) _then) = __$CatalogPetCopyWithImpl;
@override @useResult
$Res call({
 String id, String shelterId, String name, PetAge age, bool isFavorite, PetSex? sex, CatalogPetSize? size, PetHousing? housing, PetEnergy? energy, String? description, DateTime? publishedAt, CatalogPetPhoto? cover, List<PetTemperament> temperament, bool? goodWithPeople, bool? goodWithChildren, bool? goodWithOtherPets, bool? sterilized, bool? vaccinationsUpToDate, bool? dewormed
});


@override $CatalogPetPhotoCopyWith<$Res>? get cover;

}
/// @nodoc
class __$CatalogPetCopyWithImpl<$Res>
    implements _$CatalogPetCopyWith<$Res> {
  __$CatalogPetCopyWithImpl(this._self, this._then);

  final _CatalogPet _self;
  final $Res Function(_CatalogPet) _then;

/// Create a copy of CatalogPet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? shelterId = null,Object? name = null,Object? age = null,Object? isFavorite = null,Object? sex = freezed,Object? size = freezed,Object? housing = freezed,Object? energy = freezed,Object? description = freezed,Object? publishedAt = freezed,Object? cover = freezed,Object? temperament = null,Object? goodWithPeople = freezed,Object? goodWithChildren = freezed,Object? goodWithOtherPets = freezed,Object? sterilized = freezed,Object? vaccinationsUpToDate = freezed,Object? dewormed = freezed,}) {
  return _then(_CatalogPet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shelterId: null == shelterId ? _self.shelterId : shelterId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as PetAge,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as PetSex?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as CatalogPetSize?,housing: freezed == housing ? _self.housing : housing // ignore: cast_nullable_to_non_nullable
as PetHousing?,energy: freezed == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as PetEnergy?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as CatalogPetPhoto?,temperament: null == temperament ? _self._temperament : temperament // ignore: cast_nullable_to_non_nullable
as List<PetTemperament>,goodWithPeople: freezed == goodWithPeople ? _self.goodWithPeople : goodWithPeople // ignore: cast_nullable_to_non_nullable
as bool?,goodWithChildren: freezed == goodWithChildren ? _self.goodWithChildren : goodWithChildren // ignore: cast_nullable_to_non_nullable
as bool?,goodWithOtherPets: freezed == goodWithOtherPets ? _self.goodWithOtherPets : goodWithOtherPets // ignore: cast_nullable_to_non_nullable
as bool?,sterilized: freezed == sterilized ? _self.sterilized : sterilized // ignore: cast_nullable_to_non_nullable
as bool?,vaccinationsUpToDate: freezed == vaccinationsUpToDate ? _self.vaccinationsUpToDate : vaccinationsUpToDate // ignore: cast_nullable_to_non_nullable
as bool?,dewormed: freezed == dewormed ? _self.dewormed : dewormed // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of CatalogPet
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

/// @nodoc
mixin _$PetCatalogPage {

 List<CatalogPet> get pets; bool get hasMore;
/// Create a copy of PetCatalogPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetCatalogPageCopyWith<PetCatalogPage> get copyWith => _$PetCatalogPageCopyWithImpl<PetCatalogPage>(this as PetCatalogPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PetCatalogPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PetCatalogPage&&const DeepCollectionEquality().equals(other.pets, _this.pets)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore));
}


@override
int get hashCode {
  final _this = this as PetCatalogPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.pets),_this.hasMore);
}

@override
String toString() {
  final _this = this as PetCatalogPage;
  return 'PetCatalogPage(pets: ${_this.pets}, hasMore: ${_this.hasMore})';
}


}

/// @nodoc
abstract mixin class $PetCatalogPageCopyWith<$Res>  {
  factory $PetCatalogPageCopyWith(PetCatalogPage value, $Res Function(PetCatalogPage) _then) = _$PetCatalogPageCopyWithImpl;
@useResult
$Res call({
 List<CatalogPet> pets, bool hasMore
});




}
/// @nodoc
class _$PetCatalogPageCopyWithImpl<$Res>
    implements $PetCatalogPageCopyWith<$Res> {
  _$PetCatalogPageCopyWithImpl(this._self, this._then);

  final PetCatalogPage _self;
  final $Res Function(PetCatalogPage) _then;

/// Create a copy of PetCatalogPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pets = null,Object? hasMore = null,}) {
  return _then(PetCatalogPage(
pets: null == pets ? _self.pets : pets // ignore: cast_nullable_to_non_nullable
as List<CatalogPet>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PetCatalogPage].
extension PetCatalogPagePatterns on PetCatalogPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PetCatalogPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PetCatalogPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PetCatalogPage value)  $default,){
final _that = this;
switch (_that) {
case _PetCatalogPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PetCatalogPage value)?  $default,){
final _that = this;
switch (_that) {
case _PetCatalogPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CatalogPet> pets,  bool hasMore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PetCatalogPage() when $default != null:
return $default(_that.pets,_that.hasMore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CatalogPet> pets,  bool hasMore)  $default,) {final _that = this;
switch (_that) {
case _PetCatalogPage():
return $default(_that.pets,_that.hasMore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CatalogPet> pets,  bool hasMore)?  $default,) {final _that = this;
switch (_that) {
case _PetCatalogPage() when $default != null:
return $default(_that.pets,_that.hasMore);case _:
  return null;

}
}

}

/// @nodoc


class _PetCatalogPage implements PetCatalogPage {
  const _PetCatalogPage({required  List<CatalogPet> pets, required this.hasMore}): _pets = pets;
  

 final  List<CatalogPet> _pets;
@override List<CatalogPet> get pets {
  if (_pets is EqualUnmodifiableListView) return _pets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pets);
}

@override final  bool hasMore;

/// Create a copy of PetCatalogPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetCatalogPageCopyWith<_PetCatalogPage> get copyWith => __$PetCatalogPageCopyWithImpl<_PetCatalogPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PetCatalogPage&&const DeepCollectionEquality().equals(other.pets, _pets)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_pets),hasMore);
}

@override
String toString() {
    return 'PetCatalogPage(pets: $pets, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class _$PetCatalogPageCopyWith<$Res> implements $PetCatalogPageCopyWith<$Res> {
  factory _$PetCatalogPageCopyWith(_PetCatalogPage value, $Res Function(_PetCatalogPage) _then) = __$PetCatalogPageCopyWithImpl;
@override @useResult
$Res call({
 List<CatalogPet> pets, bool hasMore
});




}
/// @nodoc
class __$PetCatalogPageCopyWithImpl<$Res>
    implements _$PetCatalogPageCopyWith<$Res> {
  __$PetCatalogPageCopyWithImpl(this._self, this._then);

  final _PetCatalogPage _self;
  final $Res Function(_PetCatalogPage) _then;

/// Create a copy of PetCatalogPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pets = null,Object? hasMore = null,}) {
  return _then(_PetCatalogPage(
pets: null == pets ? _self._pets : pets // ignore: cast_nullable_to_non_nullable
as List<CatalogPet>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$CatalogPetProfile {

 CatalogPet get pet; String? get shelterName; bool get shelterIdentityVerified; List<CatalogPetPhoto> get gallery; AdoptionRequestReadiness? get adoption;
/// Create a copy of CatalogPetProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogPetProfileCopyWith<CatalogPetProfile> get copyWith => _$CatalogPetProfileCopyWithImpl<CatalogPetProfile>(this as CatalogPetProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CatalogPetProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogPetProfile&&(identical(other.pet, _this.pet) || other.pet == _this.pet)&&(identical(other.shelterName, _this.shelterName) || other.shelterName == _this.shelterName)&&(identical(other.shelterIdentityVerified, _this.shelterIdentityVerified) || other.shelterIdentityVerified == _this.shelterIdentityVerified)&&const DeepCollectionEquality().equals(other.gallery, _this.gallery)&&(identical(other.adoption, _this.adoption) || other.adoption == _this.adoption));
}


@override
int get hashCode {
  final _this = this as CatalogPetProfile;
  return Object.hash(runtimeType,_this.pet,_this.shelterName,_this.shelterIdentityVerified,const DeepCollectionEquality().hash(_this.gallery),_this.adoption);
}

@override
String toString() {
  final _this = this as CatalogPetProfile;
  return 'CatalogPetProfile(pet: ${_this.pet}, shelterName: ${_this.shelterName}, shelterIdentityVerified: ${_this.shelterIdentityVerified}, gallery: ${_this.gallery}, adoption: ${_this.adoption})';
}


}

/// @nodoc
abstract mixin class $CatalogPetProfileCopyWith<$Res>  {
  factory $CatalogPetProfileCopyWith(CatalogPetProfile value, $Res Function(CatalogPetProfile) _then) = _$CatalogPetProfileCopyWithImpl;
@useResult
$Res call({
 CatalogPet pet, String? shelterName, bool shelterIdentityVerified, List<CatalogPetPhoto> gallery, AdoptionRequestReadiness? adoption
});


$CatalogPetCopyWith<$Res> get pet;$AdoptionRequestReadinessCopyWith<$Res>? get adoption;

}
/// @nodoc
class _$CatalogPetProfileCopyWithImpl<$Res>
    implements $CatalogPetProfileCopyWith<$Res> {
  _$CatalogPetProfileCopyWithImpl(this._self, this._then);

  final CatalogPetProfile _self;
  final $Res Function(CatalogPetProfile) _then;

/// Create a copy of CatalogPetProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pet = null,Object? shelterName = freezed,Object? shelterIdentityVerified = null,Object? gallery = null,Object? adoption = freezed,}) {
  return _then(CatalogPetProfile(
pet: null == pet ? _self.pet : pet // ignore: cast_nullable_to_non_nullable
as CatalogPet,shelterName: freezed == shelterName ? _self.shelterName : shelterName // ignore: cast_nullable_to_non_nullable
as String?,shelterIdentityVerified: null == shelterIdentityVerified ? _self.shelterIdentityVerified : shelterIdentityVerified // ignore: cast_nullable_to_non_nullable
as bool,gallery: null == gallery ? _self.gallery : gallery // ignore: cast_nullable_to_non_nullable
as List<CatalogPetPhoto>,adoption: freezed == adoption ? _self.adoption : adoption // ignore: cast_nullable_to_non_nullable
as AdoptionRequestReadiness?,
  ));
}
/// Create a copy of CatalogPetProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPetCopyWith<$Res> get pet {
  
  return $CatalogPetCopyWith<$Res>(_self.pet, (value) {
    return _then(_self.copyWith(pet: value));
  });
}/// Create a copy of CatalogPetProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdoptionRequestReadinessCopyWith<$Res>? get adoption {
    if (_self.adoption == null) {
    return null;
  }

  return $AdoptionRequestReadinessCopyWith<$Res>(_self.adoption!, (value) {
    return _then(_self.copyWith(adoption: value));
  });
}
}


/// Adds pattern-matching-related methods to [CatalogPetProfile].
extension CatalogPetProfilePatterns on CatalogPetProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogPetProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogPetProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogPetProfile value)  $default,){
final _that = this;
switch (_that) {
case _CatalogPetProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogPetProfile value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogPetProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CatalogPet pet,  String? shelterName,  bool shelterIdentityVerified,  List<CatalogPetPhoto> gallery,  AdoptionRequestReadiness? adoption)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogPetProfile() when $default != null:
return $default(_that.pet,_that.shelterName,_that.shelterIdentityVerified,_that.gallery,_that.adoption);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CatalogPet pet,  String? shelterName,  bool shelterIdentityVerified,  List<CatalogPetPhoto> gallery,  AdoptionRequestReadiness? adoption)  $default,) {final _that = this;
switch (_that) {
case _CatalogPetProfile():
return $default(_that.pet,_that.shelterName,_that.shelterIdentityVerified,_that.gallery,_that.adoption);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CatalogPet pet,  String? shelterName,  bool shelterIdentityVerified,  List<CatalogPetPhoto> gallery,  AdoptionRequestReadiness? adoption)?  $default,) {final _that = this;
switch (_that) {
case _CatalogPetProfile() when $default != null:
return $default(_that.pet,_that.shelterName,_that.shelterIdentityVerified,_that.gallery,_that.adoption);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogPetProfile extends CatalogPetProfile {
  const _CatalogPetProfile({required this.pet, required this.shelterName, this.shelterIdentityVerified = false, required  List<CatalogPetPhoto> gallery, this.adoption}): _gallery = gallery,super._();
  

@override final  CatalogPet pet;
@override final  String? shelterName;
@override@JsonKey() final  bool shelterIdentityVerified;
 final  List<CatalogPetPhoto> _gallery;
@override List<CatalogPetPhoto> get gallery {
  if (_gallery is EqualUnmodifiableListView) return _gallery;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gallery);
}

@override final  AdoptionRequestReadiness? adoption;

/// Create a copy of CatalogPetProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogPetProfileCopyWith<_CatalogPetProfile> get copyWith => __$CatalogPetProfileCopyWithImpl<_CatalogPetProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogPetProfile&&(identical(other.pet, pet) || other.pet == pet)&&(identical(other.shelterName, shelterName) || other.shelterName == shelterName)&&(identical(other.shelterIdentityVerified, shelterIdentityVerified) || other.shelterIdentityVerified == shelterIdentityVerified)&&const DeepCollectionEquality().equals(other.gallery, _gallery)&&(identical(other.adoption, adoption) || other.adoption == adoption));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pet,shelterName,shelterIdentityVerified,const DeepCollectionEquality().hash(_gallery),adoption);
}

@override
String toString() {
    return 'CatalogPetProfile(pet: $pet, shelterName: $shelterName, shelterIdentityVerified: $shelterIdentityVerified, gallery: $gallery, adoption: $adoption)';
}


}

/// @nodoc
abstract mixin class _$CatalogPetProfileCopyWith<$Res> implements $CatalogPetProfileCopyWith<$Res> {
  factory _$CatalogPetProfileCopyWith(_CatalogPetProfile value, $Res Function(_CatalogPetProfile) _then) = __$CatalogPetProfileCopyWithImpl;
@override @useResult
$Res call({
 CatalogPet pet, String? shelterName, bool shelterIdentityVerified, List<CatalogPetPhoto> gallery, AdoptionRequestReadiness? adoption
});


@override $CatalogPetCopyWith<$Res> get pet;@override $AdoptionRequestReadinessCopyWith<$Res>? get adoption;

}
/// @nodoc
class __$CatalogPetProfileCopyWithImpl<$Res>
    implements _$CatalogPetProfileCopyWith<$Res> {
  __$CatalogPetProfileCopyWithImpl(this._self, this._then);

  final _CatalogPetProfile _self;
  final $Res Function(_CatalogPetProfile) _then;

/// Create a copy of CatalogPetProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pet = null,Object? shelterName = freezed,Object? shelterIdentityVerified = null,Object? gallery = null,Object? adoption = freezed,}) {
  return _then(_CatalogPetProfile(
pet: null == pet ? _self.pet : pet // ignore: cast_nullable_to_non_nullable
as CatalogPet,shelterName: freezed == shelterName ? _self.shelterName : shelterName // ignore: cast_nullable_to_non_nullable
as String?,shelterIdentityVerified: null == shelterIdentityVerified ? _self.shelterIdentityVerified : shelterIdentityVerified // ignore: cast_nullable_to_non_nullable
as bool,gallery: null == gallery ? _self._gallery : gallery // ignore: cast_nullable_to_non_nullable
as List<CatalogPetPhoto>,adoption: freezed == adoption ? _self.adoption : adoption // ignore: cast_nullable_to_non_nullable
as AdoptionRequestReadiness?,
  ));
}

/// Create a copy of CatalogPetProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPetCopyWith<$Res> get pet {
  
  return $CatalogPetCopyWith<$Res>(_self.pet, (value) {
    return _then(_self.copyWith(pet: value));
  });
}/// Create a copy of CatalogPetProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdoptionRequestReadinessCopyWith<$Res>? get adoption {
    if (_self.adoption == null) {
    return null;
  }

  return $AdoptionRequestReadinessCopyWith<$Res>(_self.adoption!, (value) {
    return _then(_self.copyWith(adoption: value));
  });
}
}

/// @nodoc
mixin _$FavoritePet {

 String get petId; DateTime get savedAt; CatalogPet? get pet; bool get isAvailable;
/// Create a copy of FavoritePet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoritePetCopyWith<FavoritePet> get copyWith => _$FavoritePetCopyWithImpl<FavoritePet>(this as FavoritePet, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FavoritePet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritePet&&(identical(other.petId, _this.petId) || other.petId == _this.petId)&&(identical(other.savedAt, _this.savedAt) || other.savedAt == _this.savedAt)&&(identical(other.pet, _this.pet) || other.pet == _this.pet)&&(identical(other.isAvailable, _this.isAvailable) || other.isAvailable == _this.isAvailable));
}


@override
int get hashCode {
  final _this = this as FavoritePet;
  return Object.hash(runtimeType,_this.petId,_this.savedAt,_this.pet,_this.isAvailable);
}

@override
String toString() {
  final _this = this as FavoritePet;
  return 'FavoritePet(petId: ${_this.petId}, savedAt: ${_this.savedAt}, pet: ${_this.pet}, isAvailable: ${_this.isAvailable})';
}


}

/// @nodoc
abstract mixin class $FavoritePetCopyWith<$Res>  {
  factory $FavoritePetCopyWith(FavoritePet value, $Res Function(FavoritePet) _then) = _$FavoritePetCopyWithImpl;
@useResult
$Res call({
 String petId, DateTime savedAt, CatalogPet? pet, bool isAvailable
});


$CatalogPetCopyWith<$Res>? get pet;

}
/// @nodoc
class _$FavoritePetCopyWithImpl<$Res>
    implements $FavoritePetCopyWith<$Res> {
  _$FavoritePetCopyWithImpl(this._self, this._then);

  final FavoritePet _self;
  final $Res Function(FavoritePet) _then;

/// Create a copy of FavoritePet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? petId = null,Object? savedAt = null,Object? pet = freezed,Object? isAvailable = null,}) {
  return _then(FavoritePet(
petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,pet: freezed == pet ? _self.pet : pet // ignore: cast_nullable_to_non_nullable
as CatalogPet?,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of FavoritePet
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPetCopyWith<$Res>? get pet {
    if (_self.pet == null) {
    return null;
  }

  return $CatalogPetCopyWith<$Res>(_self.pet!, (value) {
    return _then(_self.copyWith(pet: value));
  });
}
}


/// Adds pattern-matching-related methods to [FavoritePet].
extension FavoritePetPatterns on FavoritePet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoritePet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoritePet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoritePet value)  $default,){
final _that = this;
switch (_that) {
case _FavoritePet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoritePet value)?  $default,){
final _that = this;
switch (_that) {
case _FavoritePet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String petId,  DateTime savedAt,  CatalogPet? pet,  bool isAvailable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoritePet() when $default != null:
return $default(_that.petId,_that.savedAt,_that.pet,_that.isAvailable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String petId,  DateTime savedAt,  CatalogPet? pet,  bool isAvailable)  $default,) {final _that = this;
switch (_that) {
case _FavoritePet():
return $default(_that.petId,_that.savedAt,_that.pet,_that.isAvailable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String petId,  DateTime savedAt,  CatalogPet? pet,  bool isAvailable)?  $default,) {final _that = this;
switch (_that) {
case _FavoritePet() when $default != null:
return $default(_that.petId,_that.savedAt,_that.pet,_that.isAvailable);case _:
  return null;

}
}

}

/// @nodoc


class _FavoritePet implements FavoritePet {
  const _FavoritePet({required this.petId, required this.savedAt, required this.pet, required this.isAvailable});
  

@override final  String petId;
@override final  DateTime savedAt;
@override final  CatalogPet? pet;
@override final  bool isAvailable;

/// Create a copy of FavoritePet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoritePetCopyWith<_FavoritePet> get copyWith => __$FavoritePetCopyWithImpl<_FavoritePet>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritePet&&(identical(other.petId, petId) || other.petId == petId)&&(identical(other.savedAt, savedAt) || other.savedAt == savedAt)&&(identical(other.pet, pet) || other.pet == pet)&&(identical(other.isAvailable, isAvailable) || other.isAvailable == isAvailable));
}


@override
int get hashCode {
    return Object.hash(runtimeType,petId,savedAt,pet,isAvailable);
}

@override
String toString() {
    return 'FavoritePet(petId: $petId, savedAt: $savedAt, pet: $pet, isAvailable: $isAvailable)';
}


}

/// @nodoc
abstract mixin class _$FavoritePetCopyWith<$Res> implements $FavoritePetCopyWith<$Res> {
  factory _$FavoritePetCopyWith(_FavoritePet value, $Res Function(_FavoritePet) _then) = __$FavoritePetCopyWithImpl;
@override @useResult
$Res call({
 String petId, DateTime savedAt, CatalogPet? pet, bool isAvailable
});


@override $CatalogPetCopyWith<$Res>? get pet;

}
/// @nodoc
class __$FavoritePetCopyWithImpl<$Res>
    implements _$FavoritePetCopyWith<$Res> {
  __$FavoritePetCopyWithImpl(this._self, this._then);

  final _FavoritePet _self;
  final $Res Function(_FavoritePet) _then;

/// Create a copy of FavoritePet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? petId = null,Object? savedAt = null,Object? pet = freezed,Object? isAvailable = null,}) {
  return _then(_FavoritePet(
petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,pet: freezed == pet ? _self.pet : pet // ignore: cast_nullable_to_non_nullable
as CatalogPet?,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of FavoritePet
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogPetCopyWith<$Res>? get pet {
    if (_self.pet == null) {
    return null;
  }

  return $CatalogPetCopyWith<$Res>(_self.pet!, (value) {
    return _then(_self.copyWith(pet: value));
  });
}
}

/// @nodoc
mixin _$FavoritePetsPage {

 List<FavoritePet> get entries; bool get hasMore;
/// Create a copy of FavoritePetsPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoritePetsPageCopyWith<FavoritePetsPage> get copyWith => _$FavoritePetsPageCopyWithImpl<FavoritePetsPage>(this as FavoritePetsPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FavoritePetsPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritePetsPage&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore));
}


@override
int get hashCode {
  final _this = this as FavoritePetsPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.entries),_this.hasMore);
}

@override
String toString() {
  final _this = this as FavoritePetsPage;
  return 'FavoritePetsPage(entries: ${_this.entries}, hasMore: ${_this.hasMore})';
}


}

/// @nodoc
abstract mixin class $FavoritePetsPageCopyWith<$Res>  {
  factory $FavoritePetsPageCopyWith(FavoritePetsPage value, $Res Function(FavoritePetsPage) _then) = _$FavoritePetsPageCopyWithImpl;
@useResult
$Res call({
 List<FavoritePet> entries, bool hasMore
});




}
/// @nodoc
class _$FavoritePetsPageCopyWithImpl<$Res>
    implements $FavoritePetsPageCopyWith<$Res> {
  _$FavoritePetsPageCopyWithImpl(this._self, this._then);

  final FavoritePetsPage _self;
  final $Res Function(FavoritePetsPage) _then;

/// Create a copy of FavoritePetsPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,Object? hasMore = null,}) {
  return _then(FavoritePetsPage(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<FavoritePet>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FavoritePetsPage].
extension FavoritePetsPagePatterns on FavoritePetsPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoritePetsPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoritePetsPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoritePetsPage value)  $default,){
final _that = this;
switch (_that) {
case _FavoritePetsPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoritePetsPage value)?  $default,){
final _that = this;
switch (_that) {
case _FavoritePetsPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<FavoritePet> entries,  bool hasMore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoritePetsPage() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<FavoritePet> entries,  bool hasMore)  $default,) {final _that = this;
switch (_that) {
case _FavoritePetsPage():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<FavoritePet> entries,  bool hasMore)?  $default,) {final _that = this;
switch (_that) {
case _FavoritePetsPage() when $default != null:
return $default(_that.entries,_that.hasMore);case _:
  return null;

}
}

}

/// @nodoc


class _FavoritePetsPage implements FavoritePetsPage {
  const _FavoritePetsPage({required  List<FavoritePet> entries, required this.hasMore}): _entries = entries;
  

 final  List<FavoritePet> _entries;
@override List<FavoritePet> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

@override final  bool hasMore;

/// Create a copy of FavoritePetsPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoritePetsPageCopyWith<_FavoritePetsPage> get copyWith => __$FavoritePetsPageCopyWithImpl<_FavoritePetsPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritePetsPage&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),hasMore);
}

@override
String toString() {
    return 'FavoritePetsPage(entries: $entries, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class _$FavoritePetsPageCopyWith<$Res> implements $FavoritePetsPageCopyWith<$Res> {
  factory _$FavoritePetsPageCopyWith(_FavoritePetsPage value, $Res Function(_FavoritePetsPage) _then) = __$FavoritePetsPageCopyWithImpl;
@override @useResult
$Res call({
 List<FavoritePet> entries, bool hasMore
});




}
/// @nodoc
class __$FavoritePetsPageCopyWithImpl<$Res>
    implements _$FavoritePetsPageCopyWith<$Res> {
  __$FavoritePetsPageCopyWithImpl(this._self, this._then);

  final _FavoritePetsPage _self;
  final $Res Function(_FavoritePetsPage) _then;

/// Create a copy of FavoritePetsPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? hasMore = null,}) {
  return _then(_FavoritePetsPage(
entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<FavoritePet>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
