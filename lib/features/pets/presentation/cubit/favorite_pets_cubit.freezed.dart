// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorite_pets_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FavoritePetsLoaded {

 List<FavoritePet> get entries; bool get hasMore; bool get refreshing; bool get loadingMore; PetCatalogFailure? get refreshFailure; PetCatalogFailure? get pageFailure;
/// Create a copy of FavoritePetsLoaded
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoritePetsLoadedCopyWith<FavoritePetsLoaded> get copyWith => _$FavoritePetsLoadedCopyWithImpl<FavoritePetsLoaded>(this as FavoritePetsLoaded, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FavoritePetsLoaded;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoritePetsLoaded&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.refreshing, _this.refreshing) || other.refreshing == _this.refreshing)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.refreshFailure, _this.refreshFailure) || other.refreshFailure == _this.refreshFailure)&&(identical(other.pageFailure, _this.pageFailure) || other.pageFailure == _this.pageFailure));
}


@override
int get hashCode {
  final _this = this as FavoritePetsLoaded;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.entries),_this.hasMore,_this.refreshing,_this.loadingMore,_this.refreshFailure,_this.pageFailure);
}

@override
String toString() {
  final _this = this as FavoritePetsLoaded;
  return 'FavoritePetsLoaded(entries: ${_this.entries}, hasMore: ${_this.hasMore}, refreshing: ${_this.refreshing}, loadingMore: ${_this.loadingMore}, refreshFailure: ${_this.refreshFailure}, pageFailure: ${_this.pageFailure})';
}


}

/// @nodoc
abstract mixin class $FavoritePetsLoadedCopyWith<$Res>  {
  factory $FavoritePetsLoadedCopyWith(FavoritePetsLoaded value, $Res Function(FavoritePetsLoaded) _then) = _$FavoritePetsLoadedCopyWithImpl;
@useResult
$Res call({
 List<FavoritePet> entries, bool hasMore, bool refreshing, bool loadingMore, PetCatalogFailure? refreshFailure, PetCatalogFailure? pageFailure
});




}
/// @nodoc
class _$FavoritePetsLoadedCopyWithImpl<$Res>
    implements $FavoritePetsLoadedCopyWith<$Res> {
  _$FavoritePetsLoadedCopyWithImpl(this._self, this._then);

  final FavoritePetsLoaded _self;
  final $Res Function(FavoritePetsLoaded) _then;

/// Create a copy of FavoritePetsLoaded
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,Object? hasMore = null,Object? refreshing = null,Object? loadingMore = null,Object? refreshFailure = freezed,Object? pageFailure = freezed,}) {
  return _then(FavoritePetsLoaded(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<FavoritePet>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as PetCatalogFailure?,pageFailure: freezed == pageFailure ? _self.pageFailure : pageFailure // ignore: cast_nullable_to_non_nullable
as PetCatalogFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [FavoritePetsLoaded].
extension FavoritePetsLoadedPatterns on FavoritePetsLoaded {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoritePetsLoaded value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoritePetsLoaded() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoritePetsLoaded value)  $default,){
final _that = this;
switch (_that) {
case _FavoritePetsLoaded():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoritePetsLoaded value)?  $default,){
final _that = this;
switch (_that) {
case _FavoritePetsLoaded() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<FavoritePet> entries,  bool hasMore,  bool refreshing,  bool loadingMore,  PetCatalogFailure? refreshFailure,  PetCatalogFailure? pageFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoritePetsLoaded() when $default != null:
return $default(_that.entries,_that.hasMore,_that.refreshing,_that.loadingMore,_that.refreshFailure,_that.pageFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<FavoritePet> entries,  bool hasMore,  bool refreshing,  bool loadingMore,  PetCatalogFailure? refreshFailure,  PetCatalogFailure? pageFailure)  $default,) {final _that = this;
switch (_that) {
case _FavoritePetsLoaded():
return $default(_that.entries,_that.hasMore,_that.refreshing,_that.loadingMore,_that.refreshFailure,_that.pageFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<FavoritePet> entries,  bool hasMore,  bool refreshing,  bool loadingMore,  PetCatalogFailure? refreshFailure,  PetCatalogFailure? pageFailure)?  $default,) {final _that = this;
switch (_that) {
case _FavoritePetsLoaded() when $default != null:
return $default(_that.entries,_that.hasMore,_that.refreshing,_that.loadingMore,_that.refreshFailure,_that.pageFailure);case _:
  return null;

}
}

}

/// @nodoc


class _FavoritePetsLoaded extends FavoritePetsLoaded {
  const _FavoritePetsLoaded({required  List<FavoritePet> entries, required this.hasMore, this.refreshing = false, this.loadingMore = false, this.refreshFailure, this.pageFailure}): _entries = entries,super._();
  

 final  List<FavoritePet> _entries;
@override List<FavoritePet> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

@override final  bool hasMore;
@override@JsonKey() final  bool refreshing;
@override@JsonKey() final  bool loadingMore;
@override final  PetCatalogFailure? refreshFailure;
@override final  PetCatalogFailure? pageFailure;

/// Create a copy of FavoritePetsLoaded
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoritePetsLoadedCopyWith<_FavoritePetsLoaded> get copyWith => __$FavoritePetsLoadedCopyWithImpl<_FavoritePetsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoritePetsLoaded&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.refreshing, refreshing) || other.refreshing == refreshing)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.refreshFailure, refreshFailure) || other.refreshFailure == refreshFailure)&&(identical(other.pageFailure, pageFailure) || other.pageFailure == pageFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),hasMore,refreshing,loadingMore,refreshFailure,pageFailure);
}

@override
String toString() {
    return 'FavoritePetsLoaded(entries: $entries, hasMore: $hasMore, refreshing: $refreshing, loadingMore: $loadingMore, refreshFailure: $refreshFailure, pageFailure: $pageFailure)';
}


}

/// @nodoc
abstract mixin class _$FavoritePetsLoadedCopyWith<$Res> implements $FavoritePetsLoadedCopyWith<$Res> {
  factory _$FavoritePetsLoadedCopyWith(_FavoritePetsLoaded value, $Res Function(_FavoritePetsLoaded) _then) = __$FavoritePetsLoadedCopyWithImpl;
@override @useResult
$Res call({
 List<FavoritePet> entries, bool hasMore, bool refreshing, bool loadingMore, PetCatalogFailure? refreshFailure, PetCatalogFailure? pageFailure
});




}
/// @nodoc
class __$FavoritePetsLoadedCopyWithImpl<$Res>
    implements _$FavoritePetsLoadedCopyWith<$Res> {
  __$FavoritePetsLoadedCopyWithImpl(this._self, this._then);

  final _FavoritePetsLoaded _self;
  final $Res Function(_FavoritePetsLoaded) _then;

/// Create a copy of FavoritePetsLoaded
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? hasMore = null,Object? refreshing = null,Object? loadingMore = null,Object? refreshFailure = freezed,Object? pageFailure = freezed,}) {
  return _then(_FavoritePetsLoaded(
entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<FavoritePet>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,refreshFailure: freezed == refreshFailure ? _self.refreshFailure : refreshFailure // ignore: cast_nullable_to_non_nullable
as PetCatalogFailure?,pageFailure: freezed == pageFailure ? _self.pageFailure : pageFailure // ignore: cast_nullable_to_non_nullable
as PetCatalogFailure?,
  ));
}


}

// dart format on
