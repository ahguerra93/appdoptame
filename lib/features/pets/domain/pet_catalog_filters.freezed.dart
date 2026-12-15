// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pet_catalog_filters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PetFilterSelection {

 PetHousing get housing; PetSex get sex; Set<PetAge> get ages; bool get goodWithOtherPets; Set<PetHealth> get health; PetEnergy? get energy;
/// Create a copy of PetFilterSelection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetFilterSelectionCopyWith<PetFilterSelection> get copyWith => _$PetFilterSelectionCopyWithImpl<PetFilterSelection>(this as PetFilterSelection, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PetFilterSelection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PetFilterSelection&&(identical(other.housing, _this.housing) || other.housing == _this.housing)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&const DeepCollectionEquality().equals(other.ages, _this.ages)&&(identical(other.goodWithOtherPets, _this.goodWithOtherPets) || other.goodWithOtherPets == _this.goodWithOtherPets)&&const DeepCollectionEquality().equals(other.health, _this.health)&&(identical(other.energy, _this.energy) || other.energy == _this.energy));
}


@override
int get hashCode {
  final _this = this as PetFilterSelection;
  return Object.hash(runtimeType,_this.housing,_this.sex,const DeepCollectionEquality().hash(_this.ages),_this.goodWithOtherPets,const DeepCollectionEquality().hash(_this.health),_this.energy);
}

@override
String toString() {
  final _this = this as PetFilterSelection;
  return 'PetFilterSelection(housing: ${_this.housing}, sex: ${_this.sex}, ages: ${_this.ages}, goodWithOtherPets: ${_this.goodWithOtherPets}, health: ${_this.health}, energy: ${_this.energy})';
}


}

/// @nodoc
abstract mixin class $PetFilterSelectionCopyWith<$Res>  {
  factory $PetFilterSelectionCopyWith(PetFilterSelection value, $Res Function(PetFilterSelection) _then) = _$PetFilterSelectionCopyWithImpl;
@useResult
$Res call({
 PetHousing housing, PetSex sex, Set<PetAge> ages, bool goodWithOtherPets, Set<PetHealth> health, PetEnergy? energy
});




}
/// @nodoc
class _$PetFilterSelectionCopyWithImpl<$Res>
    implements $PetFilterSelectionCopyWith<$Res> {
  _$PetFilterSelectionCopyWithImpl(this._self, this._then);

  final PetFilterSelection _self;
  final $Res Function(PetFilterSelection) _then;

/// Create a copy of PetFilterSelection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? housing = null,Object? sex = null,Object? ages = null,Object? goodWithOtherPets = null,Object? health = null,Object? energy = freezed,}) {
  return _then(PetFilterSelection(
housing: null == housing ? _self.housing : housing // ignore: cast_nullable_to_non_nullable
as PetHousing,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as PetSex,ages: null == ages ? _self.ages : ages // ignore: cast_nullable_to_non_nullable
as Set<PetAge>,goodWithOtherPets: null == goodWithOtherPets ? _self.goodWithOtherPets : goodWithOtherPets // ignore: cast_nullable_to_non_nullable
as bool,health: null == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as Set<PetHealth>,energy: freezed == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as PetEnergy?,
  ));
}

}


/// Adds pattern-matching-related methods to [PetFilterSelection].
extension PetFilterSelectionPatterns on PetFilterSelection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PetFilterSelection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PetFilterSelection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PetFilterSelection value)  $default,){
final _that = this;
switch (_that) {
case _PetFilterSelection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PetFilterSelection value)?  $default,){
final _that = this;
switch (_that) {
case _PetFilterSelection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PetHousing housing,  PetSex sex,  Set<PetAge> ages,  bool goodWithOtherPets,  Set<PetHealth> health,  PetEnergy? energy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PetFilterSelection() when $default != null:
return $default(_that.housing,_that.sex,_that.ages,_that.goodWithOtherPets,_that.health,_that.energy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PetHousing housing,  PetSex sex,  Set<PetAge> ages,  bool goodWithOtherPets,  Set<PetHealth> health,  PetEnergy? energy)  $default,) {final _that = this;
switch (_that) {
case _PetFilterSelection():
return $default(_that.housing,_that.sex,_that.ages,_that.goodWithOtherPets,_that.health,_that.energy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PetHousing housing,  PetSex sex,  Set<PetAge> ages,  bool goodWithOtherPets,  Set<PetHealth> health,  PetEnergy? energy)?  $default,) {final _that = this;
switch (_that) {
case _PetFilterSelection() when $default != null:
return $default(_that.housing,_that.sex,_that.ages,_that.goodWithOtherPets,_that.health,_that.energy);case _:
  return null;

}
}

}

/// @nodoc


class _PetFilterSelection implements PetFilterSelection {
  const _PetFilterSelection({this.housing = PetHousing.both, this.sex = PetSex.both,  Set<PetAge> ages = const <PetAge>{}, this.goodWithOtherPets = false,  Set<PetHealth> health = const <PetHealth>{}, this.energy}): _ages = ages,_health = health;
  

@override@JsonKey() final  PetHousing housing;
@override@JsonKey() final  PetSex sex;
 final  Set<PetAge> _ages;
@override@JsonKey() Set<PetAge> get ages {
  if (_ages is EqualUnmodifiableSetView) return _ages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_ages);
}

@override@JsonKey() final  bool goodWithOtherPets;
 final  Set<PetHealth> _health;
@override@JsonKey() Set<PetHealth> get health {
  if (_health is EqualUnmodifiableSetView) return _health;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_health);
}

@override final  PetEnergy? energy;

/// Create a copy of PetFilterSelection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetFilterSelectionCopyWith<_PetFilterSelection> get copyWith => __$PetFilterSelectionCopyWithImpl<_PetFilterSelection>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PetFilterSelection&&(identical(other.housing, housing) || other.housing == housing)&&(identical(other.sex, sex) || other.sex == sex)&&const DeepCollectionEquality().equals(other.ages, _ages)&&(identical(other.goodWithOtherPets, goodWithOtherPets) || other.goodWithOtherPets == goodWithOtherPets)&&const DeepCollectionEquality().equals(other.health, _health)&&(identical(other.energy, energy) || other.energy == energy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,housing,sex,const DeepCollectionEquality().hash(_ages),goodWithOtherPets,const DeepCollectionEquality().hash(_health),energy);
}

@override
String toString() {
    return 'PetFilterSelection(housing: $housing, sex: $sex, ages: $ages, goodWithOtherPets: $goodWithOtherPets, health: $health, energy: $energy)';
}


}

/// @nodoc
abstract mixin class _$PetFilterSelectionCopyWith<$Res> implements $PetFilterSelectionCopyWith<$Res> {
  factory _$PetFilterSelectionCopyWith(_PetFilterSelection value, $Res Function(_PetFilterSelection) _then) = __$PetFilterSelectionCopyWithImpl;
@override @useResult
$Res call({
 PetHousing housing, PetSex sex, Set<PetAge> ages, bool goodWithOtherPets, Set<PetHealth> health, PetEnergy? energy
});




}
/// @nodoc
class __$PetFilterSelectionCopyWithImpl<$Res>
    implements _$PetFilterSelectionCopyWith<$Res> {
  __$PetFilterSelectionCopyWithImpl(this._self, this._then);

  final _PetFilterSelection _self;
  final $Res Function(_PetFilterSelection) _then;

/// Create a copy of PetFilterSelection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? housing = null,Object? sex = null,Object? ages = null,Object? goodWithOtherPets = null,Object? health = null,Object? energy = freezed,}) {
  return _then(_PetFilterSelection(
housing: null == housing ? _self.housing : housing // ignore: cast_nullable_to_non_nullable
as PetHousing,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as PetSex,ages: null == ages ? _self._ages : ages // ignore: cast_nullable_to_non_nullable
as Set<PetAge>,goodWithOtherPets: null == goodWithOtherPets ? _self.goodWithOtherPets : goodWithOtherPets // ignore: cast_nullable_to_non_nullable
as bool,health: null == health ? _self._health : health // ignore: cast_nullable_to_non_nullable
as Set<PetHealth>,energy: freezed == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as PetEnergy?,
  ));
}


}

// dart format on
