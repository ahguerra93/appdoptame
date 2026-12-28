// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shelter_inventory.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShelterPetCoverPhoto {

 Uri get url; DateTime get expiresAt;
/// Create a copy of ShelterPetCoverPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelterPetCoverPhotoCopyWith<ShelterPetCoverPhoto> get copyWith => _$ShelterPetCoverPhotoCopyWithImpl<ShelterPetCoverPhoto>(this as ShelterPetCoverPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShelterPetCoverPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelterPetCoverPhoto&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}


@override
int get hashCode {
  final _this = this as ShelterPetCoverPhoto;
  return Object.hash(runtimeType,_this.url,_this.expiresAt);
}

@override
String toString() {
  final _this = this as ShelterPetCoverPhoto;
  return 'ShelterPetCoverPhoto(url: ${_this.url}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $ShelterPetCoverPhotoCopyWith<$Res>  {
  factory $ShelterPetCoverPhotoCopyWith(ShelterPetCoverPhoto value, $Res Function(ShelterPetCoverPhoto) _then) = _$ShelterPetCoverPhotoCopyWithImpl;
@useResult
$Res call({
 Uri url, DateTime expiresAt
});




}
/// @nodoc
class _$ShelterPetCoverPhotoCopyWithImpl<$Res>
    implements $ShelterPetCoverPhotoCopyWith<$Res> {
  _$ShelterPetCoverPhotoCopyWithImpl(this._self, this._then);

  final ShelterPetCoverPhoto _self;
  final $Res Function(ShelterPetCoverPhoto) _then;

/// Create a copy of ShelterPetCoverPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? expiresAt = null,}) {
  return _then(ShelterPetCoverPhoto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ShelterPetCoverPhoto].
extension ShelterPetCoverPhotoPatterns on ShelterPetCoverPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelterPetCoverPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelterPetCoverPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelterPetCoverPhoto value)  $default,){
final _that = this;
switch (_that) {
case _ShelterPetCoverPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelterPetCoverPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _ShelterPetCoverPhoto() when $default != null:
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
case _ShelterPetCoverPhoto() when $default != null:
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
case _ShelterPetCoverPhoto():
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
case _ShelterPetCoverPhoto() when $default != null:
return $default(_that.url,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc


class _ShelterPetCoverPhoto implements ShelterPetCoverPhoto {
  const _ShelterPetCoverPhoto({required this.url, required this.expiresAt});
  

@override final  Uri url;
@override final  DateTime expiresAt;

/// Create a copy of ShelterPetCoverPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelterPetCoverPhotoCopyWith<_ShelterPetCoverPhoto> get copyWith => __$ShelterPetCoverPhotoCopyWithImpl<_ShelterPetCoverPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelterPetCoverPhoto&&(identical(other.url, url) || other.url == url)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url,expiresAt);
}

@override
String toString() {
    return 'ShelterPetCoverPhoto(url: $url, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$ShelterPetCoverPhotoCopyWith<$Res> implements $ShelterPetCoverPhotoCopyWith<$Res> {
  factory _$ShelterPetCoverPhotoCopyWith(_ShelterPetCoverPhoto value, $Res Function(_ShelterPetCoverPhoto) _then) = __$ShelterPetCoverPhotoCopyWithImpl;
@override @useResult
$Res call({
 Uri url, DateTime expiresAt
});




}
/// @nodoc
class __$ShelterPetCoverPhotoCopyWithImpl<$Res>
    implements _$ShelterPetCoverPhotoCopyWith<$Res> {
  __$ShelterPetCoverPhotoCopyWithImpl(this._self, this._then);

  final _ShelterPetCoverPhoto _self;
  final $Res Function(_ShelterPetCoverPhoto) _then;

/// Create a copy of ShelterPetCoverPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? expiresAt = null,}) {
  return _then(_ShelterPetCoverPhoto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$ShelterInventoryPet {

 String get id; String get name; ShelterPetAgeGroup get ageGroup; ShelterPetListingStatus get status; ShelterPetCoverPhoto? get coverPhoto; String? get description; PetSex? get sex; PetSize? get size; PetHousing? get housing; PetEnergy? get energy; List<PetTemperament> get temperament; bool? get goodWithPeople; bool? get goodWithChildren; bool? get goodWithOtherPets; bool? get sterilized; bool? get vaccinationsUpToDate; bool? get dewormed;
/// Create a copy of ShelterInventoryPet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelterInventoryPetCopyWith<ShelterInventoryPet> get copyWith => _$ShelterInventoryPetCopyWithImpl<ShelterInventoryPet>(this as ShelterInventoryPet, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShelterInventoryPet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelterInventoryPet&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.ageGroup, _this.ageGroup) || other.ageGroup == _this.ageGroup)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.coverPhoto, _this.coverPhoto) || other.coverPhoto == _this.coverPhoto)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.housing, _this.housing) || other.housing == _this.housing)&&(identical(other.energy, _this.energy) || other.energy == _this.energy)&&const DeepCollectionEquality().equals(other.temperament, _this.temperament)&&(identical(other.goodWithPeople, _this.goodWithPeople) || other.goodWithPeople == _this.goodWithPeople)&&(identical(other.goodWithChildren, _this.goodWithChildren) || other.goodWithChildren == _this.goodWithChildren)&&(identical(other.goodWithOtherPets, _this.goodWithOtherPets) || other.goodWithOtherPets == _this.goodWithOtherPets)&&(identical(other.sterilized, _this.sterilized) || other.sterilized == _this.sterilized)&&(identical(other.vaccinationsUpToDate, _this.vaccinationsUpToDate) || other.vaccinationsUpToDate == _this.vaccinationsUpToDate)&&(identical(other.dewormed, _this.dewormed) || other.dewormed == _this.dewormed));
}


@override
int get hashCode {
  final _this = this as ShelterInventoryPet;
  return Object.hash(runtimeType,_this.id,_this.name,_this.ageGroup,_this.status,_this.coverPhoto,_this.description,_this.sex,_this.size,_this.housing,_this.energy,const DeepCollectionEquality().hash(_this.temperament),_this.goodWithPeople,_this.goodWithChildren,_this.goodWithOtherPets,_this.sterilized,_this.vaccinationsUpToDate,_this.dewormed);
}

@override
String toString() {
  final _this = this as ShelterInventoryPet;
  return 'ShelterInventoryPet(id: ${_this.id}, name: ${_this.name}, ageGroup: ${_this.ageGroup}, status: ${_this.status}, coverPhoto: ${_this.coverPhoto}, description: ${_this.description}, sex: ${_this.sex}, size: ${_this.size}, housing: ${_this.housing}, energy: ${_this.energy}, temperament: ${_this.temperament}, goodWithPeople: ${_this.goodWithPeople}, goodWithChildren: ${_this.goodWithChildren}, goodWithOtherPets: ${_this.goodWithOtherPets}, sterilized: ${_this.sterilized}, vaccinationsUpToDate: ${_this.vaccinationsUpToDate}, dewormed: ${_this.dewormed})';
}


}

/// @nodoc
abstract mixin class $ShelterInventoryPetCopyWith<$Res>  {
  factory $ShelterInventoryPetCopyWith(ShelterInventoryPet value, $Res Function(ShelterInventoryPet) _then) = _$ShelterInventoryPetCopyWithImpl;
@useResult
$Res call({
 String id, String name, ShelterPetAgeGroup ageGroup, ShelterPetListingStatus status, ShelterPetCoverPhoto? coverPhoto, String? description, PetSex? sex, PetSize? size, PetHousing? housing, PetEnergy? energy, List<PetTemperament> temperament, bool? goodWithPeople, bool? goodWithChildren, bool? goodWithOtherPets, bool? sterilized, bool? vaccinationsUpToDate, bool? dewormed
});


$ShelterPetCoverPhotoCopyWith<$Res>? get coverPhoto;

}
/// @nodoc
class _$ShelterInventoryPetCopyWithImpl<$Res>
    implements $ShelterInventoryPetCopyWith<$Res> {
  _$ShelterInventoryPetCopyWithImpl(this._self, this._then);

  final ShelterInventoryPet _self;
  final $Res Function(ShelterInventoryPet) _then;

/// Create a copy of ShelterInventoryPet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? ageGroup = null,Object? status = null,Object? coverPhoto = freezed,Object? description = freezed,Object? sex = freezed,Object? size = freezed,Object? housing = freezed,Object? energy = freezed,Object? temperament = null,Object? goodWithPeople = freezed,Object? goodWithChildren = freezed,Object? goodWithOtherPets = freezed,Object? sterilized = freezed,Object? vaccinationsUpToDate = freezed,Object? dewormed = freezed,}) {
  return _then(ShelterInventoryPet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ageGroup: null == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as ShelterPetAgeGroup,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShelterPetListingStatus,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto // ignore: cast_nullable_to_non_nullable
as ShelterPetCoverPhoto?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as PetSex?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as PetSize?,housing: freezed == housing ? _self.housing : housing // ignore: cast_nullable_to_non_nullable
as PetHousing?,energy: freezed == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as PetEnergy?,temperament: null == temperament ? _self.temperament : temperament // ignore: cast_nullable_to_non_nullable
as List<PetTemperament>,goodWithPeople: freezed == goodWithPeople ? _self.goodWithPeople : goodWithPeople // ignore: cast_nullable_to_non_nullable
as bool?,goodWithChildren: freezed == goodWithChildren ? _self.goodWithChildren : goodWithChildren // ignore: cast_nullable_to_non_nullable
as bool?,goodWithOtherPets: freezed == goodWithOtherPets ? _self.goodWithOtherPets : goodWithOtherPets // ignore: cast_nullable_to_non_nullable
as bool?,sterilized: freezed == sterilized ? _self.sterilized : sterilized // ignore: cast_nullable_to_non_nullable
as bool?,vaccinationsUpToDate: freezed == vaccinationsUpToDate ? _self.vaccinationsUpToDate : vaccinationsUpToDate // ignore: cast_nullable_to_non_nullable
as bool?,dewormed: freezed == dewormed ? _self.dewormed : dewormed // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of ShelterInventoryPet
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShelterPetCoverPhotoCopyWith<$Res>? get coverPhoto {
    if (_self.coverPhoto == null) {
    return null;
  }

  return $ShelterPetCoverPhotoCopyWith<$Res>(_self.coverPhoto!, (value) {
    return _then(_self.copyWith(coverPhoto: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShelterInventoryPet].
extension ShelterInventoryPetPatterns on ShelterInventoryPet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelterInventoryPet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelterInventoryPet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelterInventoryPet value)  $default,){
final _that = this;
switch (_that) {
case _ShelterInventoryPet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelterInventoryPet value)?  $default,){
final _that = this;
switch (_that) {
case _ShelterInventoryPet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  ShelterPetAgeGroup ageGroup,  ShelterPetListingStatus status,  ShelterPetCoverPhoto? coverPhoto,  String? description,  PetSex? sex,  PetSize? size,  PetHousing? housing,  PetEnergy? energy,  List<PetTemperament> temperament,  bool? goodWithPeople,  bool? goodWithChildren,  bool? goodWithOtherPets,  bool? sterilized,  bool? vaccinationsUpToDate,  bool? dewormed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShelterInventoryPet() when $default != null:
return $default(_that.id,_that.name,_that.ageGroup,_that.status,_that.coverPhoto,_that.description,_that.sex,_that.size,_that.housing,_that.energy,_that.temperament,_that.goodWithPeople,_that.goodWithChildren,_that.goodWithOtherPets,_that.sterilized,_that.vaccinationsUpToDate,_that.dewormed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  ShelterPetAgeGroup ageGroup,  ShelterPetListingStatus status,  ShelterPetCoverPhoto? coverPhoto,  String? description,  PetSex? sex,  PetSize? size,  PetHousing? housing,  PetEnergy? energy,  List<PetTemperament> temperament,  bool? goodWithPeople,  bool? goodWithChildren,  bool? goodWithOtherPets,  bool? sterilized,  bool? vaccinationsUpToDate,  bool? dewormed)  $default,) {final _that = this;
switch (_that) {
case _ShelterInventoryPet():
return $default(_that.id,_that.name,_that.ageGroup,_that.status,_that.coverPhoto,_that.description,_that.sex,_that.size,_that.housing,_that.energy,_that.temperament,_that.goodWithPeople,_that.goodWithChildren,_that.goodWithOtherPets,_that.sterilized,_that.vaccinationsUpToDate,_that.dewormed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  ShelterPetAgeGroup ageGroup,  ShelterPetListingStatus status,  ShelterPetCoverPhoto? coverPhoto,  String? description,  PetSex? sex,  PetSize? size,  PetHousing? housing,  PetEnergy? energy,  List<PetTemperament> temperament,  bool? goodWithPeople,  bool? goodWithChildren,  bool? goodWithOtherPets,  bool? sterilized,  bool? vaccinationsUpToDate,  bool? dewormed)?  $default,) {final _that = this;
switch (_that) {
case _ShelterInventoryPet() when $default != null:
return $default(_that.id,_that.name,_that.ageGroup,_that.status,_that.coverPhoto,_that.description,_that.sex,_that.size,_that.housing,_that.energy,_that.temperament,_that.goodWithPeople,_that.goodWithChildren,_that.goodWithOtherPets,_that.sterilized,_that.vaccinationsUpToDate,_that.dewormed);case _:
  return null;

}
}

}

/// @nodoc


class _ShelterInventoryPet implements ShelterInventoryPet {
  const _ShelterInventoryPet({required this.id, required this.name, required this.ageGroup, required this.status, this.coverPhoto, this.description, this.sex, this.size, this.housing, this.energy,  List<PetTemperament> temperament = const [], this.goodWithPeople, this.goodWithChildren, this.goodWithOtherPets, this.sterilized, this.vaccinationsUpToDate, this.dewormed}): _temperament = temperament;
  

@override final  String id;
@override final  String name;
@override final  ShelterPetAgeGroup ageGroup;
@override final  ShelterPetListingStatus status;
@override final  ShelterPetCoverPhoto? coverPhoto;
@override final  String? description;
@override final  PetSex? sex;
@override final  PetSize? size;
@override final  PetHousing? housing;
@override final  PetEnergy? energy;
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

/// Create a copy of ShelterInventoryPet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelterInventoryPetCopyWith<_ShelterInventoryPet> get copyWith => __$ShelterInventoryPetCopyWithImpl<_ShelterInventoryPet>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelterInventoryPet&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.ageGroup, ageGroup) || other.ageGroup == ageGroup)&&(identical(other.status, status) || other.status == status)&&(identical(other.coverPhoto, coverPhoto) || other.coverPhoto == coverPhoto)&&(identical(other.description, description) || other.description == description)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.size, size) || other.size == size)&&(identical(other.housing, housing) || other.housing == housing)&&(identical(other.energy, energy) || other.energy == energy)&&const DeepCollectionEquality().equals(other.temperament, _temperament)&&(identical(other.goodWithPeople, goodWithPeople) || other.goodWithPeople == goodWithPeople)&&(identical(other.goodWithChildren, goodWithChildren) || other.goodWithChildren == goodWithChildren)&&(identical(other.goodWithOtherPets, goodWithOtherPets) || other.goodWithOtherPets == goodWithOtherPets)&&(identical(other.sterilized, sterilized) || other.sterilized == sterilized)&&(identical(other.vaccinationsUpToDate, vaccinationsUpToDate) || other.vaccinationsUpToDate == vaccinationsUpToDate)&&(identical(other.dewormed, dewormed) || other.dewormed == dewormed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,ageGroup,status,coverPhoto,description,sex,size,housing,energy,const DeepCollectionEquality().hash(_temperament),goodWithPeople,goodWithChildren,goodWithOtherPets,sterilized,vaccinationsUpToDate,dewormed);
}

@override
String toString() {
    return 'ShelterInventoryPet(id: $id, name: $name, ageGroup: $ageGroup, status: $status, coverPhoto: $coverPhoto, description: $description, sex: $sex, size: $size, housing: $housing, energy: $energy, temperament: $temperament, goodWithPeople: $goodWithPeople, goodWithChildren: $goodWithChildren, goodWithOtherPets: $goodWithOtherPets, sterilized: $sterilized, vaccinationsUpToDate: $vaccinationsUpToDate, dewormed: $dewormed)';
}


}

/// @nodoc
abstract mixin class _$ShelterInventoryPetCopyWith<$Res> implements $ShelterInventoryPetCopyWith<$Res> {
  factory _$ShelterInventoryPetCopyWith(_ShelterInventoryPet value, $Res Function(_ShelterInventoryPet) _then) = __$ShelterInventoryPetCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, ShelterPetAgeGroup ageGroup, ShelterPetListingStatus status, ShelterPetCoverPhoto? coverPhoto, String? description, PetSex? sex, PetSize? size, PetHousing? housing, PetEnergy? energy, List<PetTemperament> temperament, bool? goodWithPeople, bool? goodWithChildren, bool? goodWithOtherPets, bool? sterilized, bool? vaccinationsUpToDate, bool? dewormed
});


@override $ShelterPetCoverPhotoCopyWith<$Res>? get coverPhoto;

}
/// @nodoc
class __$ShelterInventoryPetCopyWithImpl<$Res>
    implements _$ShelterInventoryPetCopyWith<$Res> {
  __$ShelterInventoryPetCopyWithImpl(this._self, this._then);

  final _ShelterInventoryPet _self;
  final $Res Function(_ShelterInventoryPet) _then;

/// Create a copy of ShelterInventoryPet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? ageGroup = null,Object? status = null,Object? coverPhoto = freezed,Object? description = freezed,Object? sex = freezed,Object? size = freezed,Object? housing = freezed,Object? energy = freezed,Object? temperament = null,Object? goodWithPeople = freezed,Object? goodWithChildren = freezed,Object? goodWithOtherPets = freezed,Object? sterilized = freezed,Object? vaccinationsUpToDate = freezed,Object? dewormed = freezed,}) {
  return _then(_ShelterInventoryPet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ageGroup: null == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as ShelterPetAgeGroup,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShelterPetListingStatus,coverPhoto: freezed == coverPhoto ? _self.coverPhoto : coverPhoto // ignore: cast_nullable_to_non_nullable
as ShelterPetCoverPhoto?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as PetSex?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as PetSize?,housing: freezed == housing ? _self.housing : housing // ignore: cast_nullable_to_non_nullable
as PetHousing?,energy: freezed == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as PetEnergy?,temperament: null == temperament ? _self._temperament : temperament // ignore: cast_nullable_to_non_nullable
as List<PetTemperament>,goodWithPeople: freezed == goodWithPeople ? _self.goodWithPeople : goodWithPeople // ignore: cast_nullable_to_non_nullable
as bool?,goodWithChildren: freezed == goodWithChildren ? _self.goodWithChildren : goodWithChildren // ignore: cast_nullable_to_non_nullable
as bool?,goodWithOtherPets: freezed == goodWithOtherPets ? _self.goodWithOtherPets : goodWithOtherPets // ignore: cast_nullable_to_non_nullable
as bool?,sterilized: freezed == sterilized ? _self.sterilized : sterilized // ignore: cast_nullable_to_non_nullable
as bool?,vaccinationsUpToDate: freezed == vaccinationsUpToDate ? _self.vaccinationsUpToDate : vaccinationsUpToDate // ignore: cast_nullable_to_non_nullable
as bool?,dewormed: freezed == dewormed ? _self.dewormed : dewormed // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of ShelterInventoryPet
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShelterPetCoverPhotoCopyWith<$Res>? get coverPhoto {
    if (_self.coverPhoto == null) {
    return null;
  }

  return $ShelterPetCoverPhotoCopyWith<$Res>(_self.coverPhoto!, (value) {
    return _then(_self.copyWith(coverPhoto: value));
  });
}
}

/// @nodoc
mixin _$ShelterInventory {

 String get shelterName; bool get identityVerified; List<ShelterInventoryPet> get pets;
/// Create a copy of ShelterInventory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelterInventoryCopyWith<ShelterInventory> get copyWith => _$ShelterInventoryCopyWithImpl<ShelterInventory>(this as ShelterInventory, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShelterInventory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelterInventory&&(identical(other.shelterName, _this.shelterName) || other.shelterName == _this.shelterName)&&(identical(other.identityVerified, _this.identityVerified) || other.identityVerified == _this.identityVerified)&&const DeepCollectionEquality().equals(other.pets, _this.pets));
}


@override
int get hashCode {
  final _this = this as ShelterInventory;
  return Object.hash(runtimeType,_this.shelterName,_this.identityVerified,const DeepCollectionEquality().hash(_this.pets));
}

@override
String toString() {
  final _this = this as ShelterInventory;
  return 'ShelterInventory(shelterName: ${_this.shelterName}, identityVerified: ${_this.identityVerified}, pets: ${_this.pets})';
}


}

/// @nodoc
abstract mixin class $ShelterInventoryCopyWith<$Res>  {
  factory $ShelterInventoryCopyWith(ShelterInventory value, $Res Function(ShelterInventory) _then) = _$ShelterInventoryCopyWithImpl;
@useResult
$Res call({
 String shelterName, bool identityVerified, List<ShelterInventoryPet> pets
});




}
/// @nodoc
class _$ShelterInventoryCopyWithImpl<$Res>
    implements $ShelterInventoryCopyWith<$Res> {
  _$ShelterInventoryCopyWithImpl(this._self, this._then);

  final ShelterInventory _self;
  final $Res Function(ShelterInventory) _then;

/// Create a copy of ShelterInventory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? shelterName = null,Object? identityVerified = null,Object? pets = null,}) {
  return _then(ShelterInventory(
shelterName: null == shelterName ? _self.shelterName : shelterName // ignore: cast_nullable_to_non_nullable
as String,identityVerified: null == identityVerified ? _self.identityVerified : identityVerified // ignore: cast_nullable_to_non_nullable
as bool,pets: null == pets ? _self.pets : pets // ignore: cast_nullable_to_non_nullable
as List<ShelterInventoryPet>,
  ));
}

}


/// Adds pattern-matching-related methods to [ShelterInventory].
extension ShelterInventoryPatterns on ShelterInventory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelterInventory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelterInventory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelterInventory value)  $default,){
final _that = this;
switch (_that) {
case _ShelterInventory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelterInventory value)?  $default,){
final _that = this;
switch (_that) {
case _ShelterInventory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String shelterName,  bool identityVerified,  List<ShelterInventoryPet> pets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShelterInventory() when $default != null:
return $default(_that.shelterName,_that.identityVerified,_that.pets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String shelterName,  bool identityVerified,  List<ShelterInventoryPet> pets)  $default,) {final _that = this;
switch (_that) {
case _ShelterInventory():
return $default(_that.shelterName,_that.identityVerified,_that.pets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String shelterName,  bool identityVerified,  List<ShelterInventoryPet> pets)?  $default,) {final _that = this;
switch (_that) {
case _ShelterInventory() when $default != null:
return $default(_that.shelterName,_that.identityVerified,_that.pets);case _:
  return null;

}
}

}

/// @nodoc


class _ShelterInventory implements ShelterInventory {
  const _ShelterInventory({required this.shelterName, this.identityVerified = false, required  List<ShelterInventoryPet> pets}): _pets = pets;
  

@override final  String shelterName;
@override@JsonKey() final  bool identityVerified;
 final  List<ShelterInventoryPet> _pets;
@override List<ShelterInventoryPet> get pets {
  if (_pets is EqualUnmodifiableListView) return _pets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pets);
}


/// Create a copy of ShelterInventory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelterInventoryCopyWith<_ShelterInventory> get copyWith => __$ShelterInventoryCopyWithImpl<_ShelterInventory>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelterInventory&&(identical(other.shelterName, shelterName) || other.shelterName == shelterName)&&(identical(other.identityVerified, identityVerified) || other.identityVerified == identityVerified)&&const DeepCollectionEquality().equals(other.pets, _pets));
}


@override
int get hashCode {
    return Object.hash(runtimeType,shelterName,identityVerified,const DeepCollectionEquality().hash(_pets));
}

@override
String toString() {
    return 'ShelterInventory(shelterName: $shelterName, identityVerified: $identityVerified, pets: $pets)';
}


}

/// @nodoc
abstract mixin class _$ShelterInventoryCopyWith<$Res> implements $ShelterInventoryCopyWith<$Res> {
  factory _$ShelterInventoryCopyWith(_ShelterInventory value, $Res Function(_ShelterInventory) _then) = __$ShelterInventoryCopyWithImpl;
@override @useResult
$Res call({
 String shelterName, bool identityVerified, List<ShelterInventoryPet> pets
});




}
/// @nodoc
class __$ShelterInventoryCopyWithImpl<$Res>
    implements _$ShelterInventoryCopyWith<$Res> {
  __$ShelterInventoryCopyWithImpl(this._self, this._then);

  final _ShelterInventory _self;
  final $Res Function(_ShelterInventory) _then;

/// Create a copy of ShelterInventory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? shelterName = null,Object? identityVerified = null,Object? pets = null,}) {
  return _then(_ShelterInventory(
shelterName: null == shelterName ? _self.shelterName : shelterName // ignore: cast_nullable_to_non_nullable
as String,identityVerified: null == identityVerified ? _self.identityVerified : identityVerified // ignore: cast_nullable_to_non_nullable
as bool,pets: null == pets ? _self._pets : pets // ignore: cast_nullable_to_non_nullable
as List<ShelterInventoryPet>,
  ));
}


}

// dart format on
