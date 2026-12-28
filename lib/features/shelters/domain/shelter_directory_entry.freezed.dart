// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shelter_directory_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShelterDirectoryEntry {

 String get id; String get name; String get city; bool get identityVerified; ShelterCover? get cover;
/// Create a copy of ShelterDirectoryEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShelterDirectoryEntryCopyWith<ShelterDirectoryEntry> get copyWith => _$ShelterDirectoryEntryCopyWithImpl<ShelterDirectoryEntry>(this as ShelterDirectoryEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShelterDirectoryEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShelterDirectoryEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.identityVerified, _this.identityVerified) || other.identityVerified == _this.identityVerified)&&(identical(other.cover, _this.cover) || other.cover == _this.cover));
}


@override
int get hashCode {
  final _this = this as ShelterDirectoryEntry;
  return Object.hash(runtimeType,_this.id,_this.name,_this.city,_this.identityVerified,_this.cover);
}

@override
String toString() {
  final _this = this as ShelterDirectoryEntry;
  return 'ShelterDirectoryEntry(id: ${_this.id}, name: ${_this.name}, city: ${_this.city}, identityVerified: ${_this.identityVerified}, cover: ${_this.cover})';
}


}

/// @nodoc
abstract mixin class $ShelterDirectoryEntryCopyWith<$Res>  {
  factory $ShelterDirectoryEntryCopyWith(ShelterDirectoryEntry value, $Res Function(ShelterDirectoryEntry) _then) = _$ShelterDirectoryEntryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String city, bool identityVerified, ShelterCover? cover
});


$ShelterCoverCopyWith<$Res>? get cover;

}
/// @nodoc
class _$ShelterDirectoryEntryCopyWithImpl<$Res>
    implements $ShelterDirectoryEntryCopyWith<$Res> {
  _$ShelterDirectoryEntryCopyWithImpl(this._self, this._then);

  final ShelterDirectoryEntry _self;
  final $Res Function(ShelterDirectoryEntry) _then;

/// Create a copy of ShelterDirectoryEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? city = null,Object? identityVerified = null,Object? cover = freezed,}) {
  return _then(ShelterDirectoryEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,identityVerified: null == identityVerified ? _self.identityVerified : identityVerified // ignore: cast_nullable_to_non_nullable
as bool,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as ShelterCover?,
  ));
}
/// Create a copy of ShelterDirectoryEntry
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


/// Adds pattern-matching-related methods to [ShelterDirectoryEntry].
extension ShelterDirectoryEntryPatterns on ShelterDirectoryEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShelterDirectoryEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShelterDirectoryEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShelterDirectoryEntry value)  $default,){
final _that = this;
switch (_that) {
case _ShelterDirectoryEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShelterDirectoryEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ShelterDirectoryEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String city,  bool identityVerified,  ShelterCover? cover)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShelterDirectoryEntry() when $default != null:
return $default(_that.id,_that.name,_that.city,_that.identityVerified,_that.cover);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String city,  bool identityVerified,  ShelterCover? cover)  $default,) {final _that = this;
switch (_that) {
case _ShelterDirectoryEntry():
return $default(_that.id,_that.name,_that.city,_that.identityVerified,_that.cover);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String city,  bool identityVerified,  ShelterCover? cover)?  $default,) {final _that = this;
switch (_that) {
case _ShelterDirectoryEntry() when $default != null:
return $default(_that.id,_that.name,_that.city,_that.identityVerified,_that.cover);case _:
  return null;

}
}

}

/// @nodoc


class _ShelterDirectoryEntry implements ShelterDirectoryEntry {
  const _ShelterDirectoryEntry({required this.id, required this.name, required this.city, this.identityVerified = false, this.cover});
  

@override final  String id;
@override final  String name;
@override final  String city;
@override@JsonKey() final  bool identityVerified;
@override final  ShelterCover? cover;

/// Create a copy of ShelterDirectoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShelterDirectoryEntryCopyWith<_ShelterDirectoryEntry> get copyWith => __$ShelterDirectoryEntryCopyWithImpl<_ShelterDirectoryEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShelterDirectoryEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.city, city) || other.city == city)&&(identical(other.identityVerified, identityVerified) || other.identityVerified == identityVerified)&&(identical(other.cover, cover) || other.cover == cover));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,city,identityVerified,cover);
}

@override
String toString() {
    return 'ShelterDirectoryEntry(id: $id, name: $name, city: $city, identityVerified: $identityVerified, cover: $cover)';
}


}

/// @nodoc
abstract mixin class _$ShelterDirectoryEntryCopyWith<$Res> implements $ShelterDirectoryEntryCopyWith<$Res> {
  factory _$ShelterDirectoryEntryCopyWith(_ShelterDirectoryEntry value, $Res Function(_ShelterDirectoryEntry) _then) = __$ShelterDirectoryEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String city, bool identityVerified, ShelterCover? cover
});


@override $ShelterCoverCopyWith<$Res>? get cover;

}
/// @nodoc
class __$ShelterDirectoryEntryCopyWithImpl<$Res>
    implements _$ShelterDirectoryEntryCopyWith<$Res> {
  __$ShelterDirectoryEntryCopyWithImpl(this._self, this._then);

  final _ShelterDirectoryEntry _self;
  final $Res Function(_ShelterDirectoryEntry) _then;

/// Create a copy of ShelterDirectoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? city = null,Object? identityVerified = null,Object? cover = freezed,}) {
  return _then(_ShelterDirectoryEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,identityVerified: null == identityVerified ? _self.identityVerified : identityVerified // ignore: cast_nullable_to_non_nullable
as bool,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as ShelterCover?,
  ));
}

/// Create a copy of ShelterDirectoryEntry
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

// dart format on
