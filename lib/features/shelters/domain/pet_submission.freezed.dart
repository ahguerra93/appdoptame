// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pet_submission.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PetDetails {

 String get name; ShelterPetAgeGroup get ageGroup; PetSex get sex; PetSize get size; String? get description; PetHousing? get housing; PetEnergy? get energy; bool? get sterilized; bool? get vaccinationsUpToDate; bool? get dewormed; bool? get goodWithOtherPets; bool? get goodWithPeople;
/// Create a copy of PetDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetDetailsCopyWith<PetDetails> get copyWith => _$PetDetailsCopyWithImpl<PetDetails>(this as PetDetails, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PetDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PetDetails&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.ageGroup, _this.ageGroup) || other.ageGroup == _this.ageGroup)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.housing, _this.housing) || other.housing == _this.housing)&&(identical(other.energy, _this.energy) || other.energy == _this.energy)&&(identical(other.sterilized, _this.sterilized) || other.sterilized == _this.sterilized)&&(identical(other.vaccinationsUpToDate, _this.vaccinationsUpToDate) || other.vaccinationsUpToDate == _this.vaccinationsUpToDate)&&(identical(other.dewormed, _this.dewormed) || other.dewormed == _this.dewormed)&&(identical(other.goodWithOtherPets, _this.goodWithOtherPets) || other.goodWithOtherPets == _this.goodWithOtherPets)&&(identical(other.goodWithPeople, _this.goodWithPeople) || other.goodWithPeople == _this.goodWithPeople));
}


@override
int get hashCode {
  final _this = this as PetDetails;
  return Object.hash(runtimeType,_this.name,_this.ageGroup,_this.sex,_this.size,_this.description,_this.housing,_this.energy,_this.sterilized,_this.vaccinationsUpToDate,_this.dewormed,_this.goodWithOtherPets,_this.goodWithPeople);
}

@override
String toString() {
  final _this = this as PetDetails;
  return 'PetDetails(name: ${_this.name}, ageGroup: ${_this.ageGroup}, sex: ${_this.sex}, size: ${_this.size}, description: ${_this.description}, housing: ${_this.housing}, energy: ${_this.energy}, sterilized: ${_this.sterilized}, vaccinationsUpToDate: ${_this.vaccinationsUpToDate}, dewormed: ${_this.dewormed}, goodWithOtherPets: ${_this.goodWithOtherPets}, goodWithPeople: ${_this.goodWithPeople})';
}


}

/// @nodoc
abstract mixin class $PetDetailsCopyWith<$Res>  {
  factory $PetDetailsCopyWith(PetDetails value, $Res Function(PetDetails) _then) = _$PetDetailsCopyWithImpl;
@useResult
$Res call({
 String name, ShelterPetAgeGroup ageGroup, PetSex sex, PetSize size, String? description, PetHousing? housing, PetEnergy? energy, bool? sterilized, bool? vaccinationsUpToDate, bool? dewormed, bool? goodWithOtherPets, bool? goodWithPeople
});




}
/// @nodoc
class _$PetDetailsCopyWithImpl<$Res>
    implements $PetDetailsCopyWith<$Res> {
  _$PetDetailsCopyWithImpl(this._self, this._then);

  final PetDetails _self;
  final $Res Function(PetDetails) _then;

/// Create a copy of PetDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? ageGroup = null,Object? sex = null,Object? size = null,Object? description = freezed,Object? housing = freezed,Object? energy = freezed,Object? sterilized = freezed,Object? vaccinationsUpToDate = freezed,Object? dewormed = freezed,Object? goodWithOtherPets = freezed,Object? goodWithPeople = freezed,}) {
  return _then(PetDetails(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ageGroup: null == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as ShelterPetAgeGroup,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as PetSex,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as PetSize,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,housing: freezed == housing ? _self.housing : housing // ignore: cast_nullable_to_non_nullable
as PetHousing?,energy: freezed == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as PetEnergy?,sterilized: freezed == sterilized ? _self.sterilized : sterilized // ignore: cast_nullable_to_non_nullable
as bool?,vaccinationsUpToDate: freezed == vaccinationsUpToDate ? _self.vaccinationsUpToDate : vaccinationsUpToDate // ignore: cast_nullable_to_non_nullable
as bool?,dewormed: freezed == dewormed ? _self.dewormed : dewormed // ignore: cast_nullable_to_non_nullable
as bool?,goodWithOtherPets: freezed == goodWithOtherPets ? _self.goodWithOtherPets : goodWithOtherPets // ignore: cast_nullable_to_non_nullable
as bool?,goodWithPeople: freezed == goodWithPeople ? _self.goodWithPeople : goodWithPeople // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [PetDetails].
extension PetDetailsPatterns on PetDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PetDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PetDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PetDetails value)  $default,){
final _that = this;
switch (_that) {
case _PetDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PetDetails value)?  $default,){
final _that = this;
switch (_that) {
case _PetDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  ShelterPetAgeGroup ageGroup,  PetSex sex,  PetSize size,  String? description,  PetHousing? housing,  PetEnergy? energy,  bool? sterilized,  bool? vaccinationsUpToDate,  bool? dewormed,  bool? goodWithOtherPets,  bool? goodWithPeople)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PetDetails() when $default != null:
return $default(_that.name,_that.ageGroup,_that.sex,_that.size,_that.description,_that.housing,_that.energy,_that.sterilized,_that.vaccinationsUpToDate,_that.dewormed,_that.goodWithOtherPets,_that.goodWithPeople);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  ShelterPetAgeGroup ageGroup,  PetSex sex,  PetSize size,  String? description,  PetHousing? housing,  PetEnergy? energy,  bool? sterilized,  bool? vaccinationsUpToDate,  bool? dewormed,  bool? goodWithOtherPets,  bool? goodWithPeople)  $default,) {final _that = this;
switch (_that) {
case _PetDetails():
return $default(_that.name,_that.ageGroup,_that.sex,_that.size,_that.description,_that.housing,_that.energy,_that.sterilized,_that.vaccinationsUpToDate,_that.dewormed,_that.goodWithOtherPets,_that.goodWithPeople);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  ShelterPetAgeGroup ageGroup,  PetSex sex,  PetSize size,  String? description,  PetHousing? housing,  PetEnergy? energy,  bool? sterilized,  bool? vaccinationsUpToDate,  bool? dewormed,  bool? goodWithOtherPets,  bool? goodWithPeople)?  $default,) {final _that = this;
switch (_that) {
case _PetDetails() when $default != null:
return $default(_that.name,_that.ageGroup,_that.sex,_that.size,_that.description,_that.housing,_that.energy,_that.sterilized,_that.vaccinationsUpToDate,_that.dewormed,_that.goodWithOtherPets,_that.goodWithPeople);case _:
  return null;

}
}

}

/// @nodoc


class _PetDetails implements PetDetails {
  const _PetDetails({required this.name, required this.ageGroup, required this.sex, required this.size, this.description, this.housing, this.energy, this.sterilized, this.vaccinationsUpToDate, this.dewormed, this.goodWithOtherPets, this.goodWithPeople});
  

@override final  String name;
@override final  ShelterPetAgeGroup ageGroup;
@override final  PetSex sex;
@override final  PetSize size;
@override final  String? description;
@override final  PetHousing? housing;
@override final  PetEnergy? energy;
@override final  bool? sterilized;
@override final  bool? vaccinationsUpToDate;
@override final  bool? dewormed;
@override final  bool? goodWithOtherPets;
@override final  bool? goodWithPeople;

/// Create a copy of PetDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetDetailsCopyWith<_PetDetails> get copyWith => __$PetDetailsCopyWithImpl<_PetDetails>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PetDetails&&(identical(other.name, name) || other.name == name)&&(identical(other.ageGroup, ageGroup) || other.ageGroup == ageGroup)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.size, size) || other.size == size)&&(identical(other.description, description) || other.description == description)&&(identical(other.housing, housing) || other.housing == housing)&&(identical(other.energy, energy) || other.energy == energy)&&(identical(other.sterilized, sterilized) || other.sterilized == sterilized)&&(identical(other.vaccinationsUpToDate, vaccinationsUpToDate) || other.vaccinationsUpToDate == vaccinationsUpToDate)&&(identical(other.dewormed, dewormed) || other.dewormed == dewormed)&&(identical(other.goodWithOtherPets, goodWithOtherPets) || other.goodWithOtherPets == goodWithOtherPets)&&(identical(other.goodWithPeople, goodWithPeople) || other.goodWithPeople == goodWithPeople));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,ageGroup,sex,size,description,housing,energy,sterilized,vaccinationsUpToDate,dewormed,goodWithOtherPets,goodWithPeople);
}

@override
String toString() {
    return 'PetDetails(name: $name, ageGroup: $ageGroup, sex: $sex, size: $size, description: $description, housing: $housing, energy: $energy, sterilized: $sterilized, vaccinationsUpToDate: $vaccinationsUpToDate, dewormed: $dewormed, goodWithOtherPets: $goodWithOtherPets, goodWithPeople: $goodWithPeople)';
}


}

/// @nodoc
abstract mixin class _$PetDetailsCopyWith<$Res> implements $PetDetailsCopyWith<$Res> {
  factory _$PetDetailsCopyWith(_PetDetails value, $Res Function(_PetDetails) _then) = __$PetDetailsCopyWithImpl;
@override @useResult
$Res call({
 String name, ShelterPetAgeGroup ageGroup, PetSex sex, PetSize size, String? description, PetHousing? housing, PetEnergy? energy, bool? sterilized, bool? vaccinationsUpToDate, bool? dewormed, bool? goodWithOtherPets, bool? goodWithPeople
});




}
/// @nodoc
class __$PetDetailsCopyWithImpl<$Res>
    implements _$PetDetailsCopyWith<$Res> {
  __$PetDetailsCopyWithImpl(this._self, this._then);

  final _PetDetails _self;
  final $Res Function(_PetDetails) _then;

/// Create a copy of PetDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? ageGroup = null,Object? sex = null,Object? size = null,Object? description = freezed,Object? housing = freezed,Object? energy = freezed,Object? sterilized = freezed,Object? vaccinationsUpToDate = freezed,Object? dewormed = freezed,Object? goodWithOtherPets = freezed,Object? goodWithPeople = freezed,}) {
  return _then(_PetDetails(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ageGroup: null == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as ShelterPetAgeGroup,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as PetSex,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as PetSize,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,housing: freezed == housing ? _self.housing : housing // ignore: cast_nullable_to_non_nullable
as PetHousing?,energy: freezed == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as PetEnergy?,sterilized: freezed == sterilized ? _self.sterilized : sterilized // ignore: cast_nullable_to_non_nullable
as bool?,vaccinationsUpToDate: freezed == vaccinationsUpToDate ? _self.vaccinationsUpToDate : vaccinationsUpToDate // ignore: cast_nullable_to_non_nullable
as bool?,dewormed: freezed == dewormed ? _self.dewormed : dewormed // ignore: cast_nullable_to_non_nullable
as bool?,goodWithOtherPets: freezed == goodWithOtherPets ? _self.goodWithOtherPets : goodWithOtherPets // ignore: cast_nullable_to_non_nullable
as bool?,goodWithPeople: freezed == goodWithPeople ? _self.goodWithPeople : goodWithPeople // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

/// @nodoc
mixin _$PetPhotoReference {

 String get provider; String get bucket; String get objectKey;
/// Create a copy of PetPhotoReference
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetPhotoReferenceCopyWith<PetPhotoReference> get copyWith => _$PetPhotoReferenceCopyWithImpl<PetPhotoReference>(this as PetPhotoReference, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PetPhotoReference;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PetPhotoReference&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.bucket, _this.bucket) || other.bucket == _this.bucket)&&(identical(other.objectKey, _this.objectKey) || other.objectKey == _this.objectKey));
}


@override
int get hashCode {
  final _this = this as PetPhotoReference;
  return Object.hash(runtimeType,_this.provider,_this.bucket,_this.objectKey);
}

@override
String toString() {
  final _this = this as PetPhotoReference;
  return 'PetPhotoReference(provider: ${_this.provider}, bucket: ${_this.bucket}, objectKey: ${_this.objectKey})';
}


}

/// @nodoc
abstract mixin class $PetPhotoReferenceCopyWith<$Res>  {
  factory $PetPhotoReferenceCopyWith(PetPhotoReference value, $Res Function(PetPhotoReference) _then) = _$PetPhotoReferenceCopyWithImpl;
@useResult
$Res call({
 String provider, String bucket, String objectKey
});




}
/// @nodoc
class _$PetPhotoReferenceCopyWithImpl<$Res>
    implements $PetPhotoReferenceCopyWith<$Res> {
  _$PetPhotoReferenceCopyWithImpl(this._self, this._then);

  final PetPhotoReference _self;
  final $Res Function(PetPhotoReference) _then;

/// Create a copy of PetPhotoReference
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? provider = null,Object? bucket = null,Object? objectKey = null,}) {
  return _then(PetPhotoReference(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,bucket: null == bucket ? _self.bucket : bucket // ignore: cast_nullable_to_non_nullable
as String,objectKey: null == objectKey ? _self.objectKey : objectKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PetPhotoReference].
extension PetPhotoReferencePatterns on PetPhotoReference {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PetPhotoReference value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PetPhotoReference() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PetPhotoReference value)  $default,){
final _that = this;
switch (_that) {
case _PetPhotoReference():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PetPhotoReference value)?  $default,){
final _that = this;
switch (_that) {
case _PetPhotoReference() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String provider,  String bucket,  String objectKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PetPhotoReference() when $default != null:
return $default(_that.provider,_that.bucket,_that.objectKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String provider,  String bucket,  String objectKey)  $default,) {final _that = this;
switch (_that) {
case _PetPhotoReference():
return $default(_that.provider,_that.bucket,_that.objectKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String provider,  String bucket,  String objectKey)?  $default,) {final _that = this;
switch (_that) {
case _PetPhotoReference() when $default != null:
return $default(_that.provider,_that.bucket,_that.objectKey);case _:
  return null;

}
}

}

/// @nodoc


class _PetPhotoReference implements PetPhotoReference {
  const _PetPhotoReference({required this.provider, required this.bucket, required this.objectKey});
  

@override final  String provider;
@override final  String bucket;
@override final  String objectKey;

/// Create a copy of PetPhotoReference
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetPhotoReferenceCopyWith<_PetPhotoReference> get copyWith => __$PetPhotoReferenceCopyWithImpl<_PetPhotoReference>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PetPhotoReference&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.bucket, bucket) || other.bucket == bucket)&&(identical(other.objectKey, objectKey) || other.objectKey == objectKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,provider,bucket,objectKey);
}

@override
String toString() {
    return 'PetPhotoReference(provider: $provider, bucket: $bucket, objectKey: $objectKey)';
}


}

/// @nodoc
abstract mixin class _$PetPhotoReferenceCopyWith<$Res> implements $PetPhotoReferenceCopyWith<$Res> {
  factory _$PetPhotoReferenceCopyWith(_PetPhotoReference value, $Res Function(_PetPhotoReference) _then) = __$PetPhotoReferenceCopyWithImpl;
@override @useResult
$Res call({
 String provider, String bucket, String objectKey
});




}
/// @nodoc
class __$PetPhotoReferenceCopyWithImpl<$Res>
    implements _$PetPhotoReferenceCopyWith<$Res> {
  __$PetPhotoReferenceCopyWithImpl(this._self, this._then);

  final _PetPhotoReference _self;
  final $Res Function(_PetPhotoReference) _then;

/// Create a copy of PetPhotoReference
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? provider = null,Object? bucket = null,Object? objectKey = null,}) {
  return _then(_PetPhotoReference(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,bucket: null == bucket ? _self.bucket : bucket // ignore: cast_nullable_to_non_nullable
as String,objectKey: null == objectKey ? _self.objectKey : objectKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
