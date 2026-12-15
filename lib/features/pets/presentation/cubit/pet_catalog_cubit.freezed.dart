// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pet_catalog_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PetCatalogLoaded {

 List<({int page, CatalogPet pet,})> get cards; int get deckId; int get nextPage; bool get hasMore; int get position; bool get loadingMore; PetCatalogFailure? get pageFailure; Set<String> get pendingFavoriteIds;
/// Create a copy of PetCatalogLoaded
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetCatalogLoadedCopyWith<PetCatalogLoaded> get copyWith => _$PetCatalogLoadedCopyWithImpl<PetCatalogLoaded>(this as PetCatalogLoaded, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PetCatalogLoaded;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PetCatalogLoaded&&const DeepCollectionEquality().equals(other.cards, _this.cards)&&(identical(other.deckId, _this.deckId) || other.deckId == _this.deckId)&&(identical(other.nextPage, _this.nextPage) || other.nextPage == _this.nextPage)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.pageFailure, _this.pageFailure) || other.pageFailure == _this.pageFailure)&&const DeepCollectionEquality().equals(other.pendingFavoriteIds, _this.pendingFavoriteIds));
}


@override
int get hashCode {
  final _this = this as PetCatalogLoaded;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.cards),_this.deckId,_this.nextPage,_this.hasMore,_this.position,_this.loadingMore,_this.pageFailure,const DeepCollectionEquality().hash(_this.pendingFavoriteIds));
}

@override
String toString() {
  final _this = this as PetCatalogLoaded;
  return 'PetCatalogLoaded(cards: ${_this.cards}, deckId: ${_this.deckId}, nextPage: ${_this.nextPage}, hasMore: ${_this.hasMore}, position: ${_this.position}, loadingMore: ${_this.loadingMore}, pageFailure: ${_this.pageFailure}, pendingFavoriteIds: ${_this.pendingFavoriteIds})';
}


}

/// @nodoc
abstract mixin class $PetCatalogLoadedCopyWith<$Res>  {
  factory $PetCatalogLoadedCopyWith(PetCatalogLoaded value, $Res Function(PetCatalogLoaded) _then) = _$PetCatalogLoadedCopyWithImpl;
@useResult
$Res call({
 List<({int page, CatalogPet pet,})> cards, int deckId, int nextPage, bool hasMore, int position, bool loadingMore, PetCatalogFailure? pageFailure, Set<String> pendingFavoriteIds
});




}
/// @nodoc
class _$PetCatalogLoadedCopyWithImpl<$Res>
    implements $PetCatalogLoadedCopyWith<$Res> {
  _$PetCatalogLoadedCopyWithImpl(this._self, this._then);

  final PetCatalogLoaded _self;
  final $Res Function(PetCatalogLoaded) _then;

/// Create a copy of PetCatalogLoaded
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cards = null,Object? deckId = null,Object? nextPage = null,Object? hasMore = null,Object? position = null,Object? loadingMore = null,Object? pageFailure = freezed,Object? pendingFavoriteIds = null,}) {
  return _then(PetCatalogLoaded(
cards: null == cards ? _self.cards : cards // ignore: cast_nullable_to_non_nullable
as List<({int page, CatalogPet pet,})>,deckId: null == deckId ? _self.deckId : deckId // ignore: cast_nullable_to_non_nullable
as int,nextPage: null == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,pageFailure: freezed == pageFailure ? _self.pageFailure : pageFailure // ignore: cast_nullable_to_non_nullable
as PetCatalogFailure?,pendingFavoriteIds: null == pendingFavoriteIds ? _self.pendingFavoriteIds : pendingFavoriteIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [PetCatalogLoaded].
extension PetCatalogLoadedPatterns on PetCatalogLoaded {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PetCatalogLoaded value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PetCatalogLoaded() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PetCatalogLoaded value)  $default,){
final _that = this;
switch (_that) {
case _PetCatalogLoaded():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PetCatalogLoaded value)?  $default,){
final _that = this;
switch (_that) {
case _PetCatalogLoaded() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<({int page, CatalogPet pet,})> cards,  int deckId,  int nextPage,  bool hasMore,  int position,  bool loadingMore,  PetCatalogFailure? pageFailure,  Set<String> pendingFavoriteIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PetCatalogLoaded() when $default != null:
return $default(_that.cards,_that.deckId,_that.nextPage,_that.hasMore,_that.position,_that.loadingMore,_that.pageFailure,_that.pendingFavoriteIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<({int page, CatalogPet pet,})> cards,  int deckId,  int nextPage,  bool hasMore,  int position,  bool loadingMore,  PetCatalogFailure? pageFailure,  Set<String> pendingFavoriteIds)  $default,) {final _that = this;
switch (_that) {
case _PetCatalogLoaded():
return $default(_that.cards,_that.deckId,_that.nextPage,_that.hasMore,_that.position,_that.loadingMore,_that.pageFailure,_that.pendingFavoriteIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<({int page, CatalogPet pet,})> cards,  int deckId,  int nextPage,  bool hasMore,  int position,  bool loadingMore,  PetCatalogFailure? pageFailure,  Set<String> pendingFavoriteIds)?  $default,) {final _that = this;
switch (_that) {
case _PetCatalogLoaded() when $default != null:
return $default(_that.cards,_that.deckId,_that.nextPage,_that.hasMore,_that.position,_that.loadingMore,_that.pageFailure,_that.pendingFavoriteIds);case _:
  return null;

}
}

}

/// @nodoc


class _PetCatalogLoaded extends PetCatalogLoaded {
  const _PetCatalogLoaded({required  List<({int page, CatalogPet pet,})> cards, required this.deckId, required this.nextPage, required this.hasMore, this.position = 0, this.loadingMore = false, this.pageFailure,  Set<String> pendingFavoriteIds = const <String>{}}): _cards = cards,_pendingFavoriteIds = pendingFavoriteIds,super._();
  

 final  List<({int page, CatalogPet pet,})> _cards;
@override List<({int page, CatalogPet pet,})> get cards {
  if (_cards is EqualUnmodifiableListView) return _cards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cards);
}

@override final  int deckId;
@override final  int nextPage;
@override final  bool hasMore;
@override@JsonKey() final  int position;
@override@JsonKey() final  bool loadingMore;
@override final  PetCatalogFailure? pageFailure;
 final  Set<String> _pendingFavoriteIds;
@override@JsonKey() Set<String> get pendingFavoriteIds {
  if (_pendingFavoriteIds is EqualUnmodifiableSetView) return _pendingFavoriteIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pendingFavoriteIds);
}


/// Create a copy of PetCatalogLoaded
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetCatalogLoadedCopyWith<_PetCatalogLoaded> get copyWith => __$PetCatalogLoadedCopyWithImpl<_PetCatalogLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PetCatalogLoaded&&const DeepCollectionEquality().equals(other.cards, _cards)&&(identical(other.deckId, deckId) || other.deckId == deckId)&&(identical(other.nextPage, nextPage) || other.nextPage == nextPage)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.position, position) || other.position == position)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.pageFailure, pageFailure) || other.pageFailure == pageFailure)&&const DeepCollectionEquality().equals(other.pendingFavoriteIds, _pendingFavoriteIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_cards),deckId,nextPage,hasMore,position,loadingMore,pageFailure,const DeepCollectionEquality().hash(_pendingFavoriteIds));
}

@override
String toString() {
    return 'PetCatalogLoaded(cards: $cards, deckId: $deckId, nextPage: $nextPage, hasMore: $hasMore, position: $position, loadingMore: $loadingMore, pageFailure: $pageFailure, pendingFavoriteIds: $pendingFavoriteIds)';
}


}

/// @nodoc
abstract mixin class _$PetCatalogLoadedCopyWith<$Res> implements $PetCatalogLoadedCopyWith<$Res> {
  factory _$PetCatalogLoadedCopyWith(_PetCatalogLoaded value, $Res Function(_PetCatalogLoaded) _then) = __$PetCatalogLoadedCopyWithImpl;
@override @useResult
$Res call({
 List<({int page, CatalogPet pet,})> cards, int deckId, int nextPage, bool hasMore, int position, bool loadingMore, PetCatalogFailure? pageFailure, Set<String> pendingFavoriteIds
});




}
/// @nodoc
class __$PetCatalogLoadedCopyWithImpl<$Res>
    implements _$PetCatalogLoadedCopyWith<$Res> {
  __$PetCatalogLoadedCopyWithImpl(this._self, this._then);

  final _PetCatalogLoaded _self;
  final $Res Function(_PetCatalogLoaded) _then;

/// Create a copy of PetCatalogLoaded
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cards = null,Object? deckId = null,Object? nextPage = null,Object? hasMore = null,Object? position = null,Object? loadingMore = null,Object? pageFailure = freezed,Object? pendingFavoriteIds = null,}) {
  return _then(_PetCatalogLoaded(
cards: null == cards ? _self._cards : cards // ignore: cast_nullable_to_non_nullable
as List<({int page, CatalogPet pet,})>,deckId: null == deckId ? _self.deckId : deckId // ignore: cast_nullable_to_non_nullable
as int,nextPage: null == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,pageFailure: freezed == pageFailure ? _self.pageFailure : pageFailure // ignore: cast_nullable_to_non_nullable
as PetCatalogFailure?,pendingFavoriteIds: null == pendingFavoriteIds ? _self._pendingFavoriteIds : pendingFavoriteIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
