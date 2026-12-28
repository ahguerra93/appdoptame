import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/pet_attributes.dart';
import '../domain/pet_catalog.dart';
import '../domain/pet_catalog_filters.dart';
import '../domain/pet_catalog_repository.dart';
import 'adoption_request_readiness_response.dart';
import 'catalog_pet_row.dart';
import 'favorite_pet_row.dart';

final class SupabasePetCatalogRepository implements PetCatalogRepository {
  const SupabasePetCatalogRepository(this._client);

  static const _pageSize = 20;
  static const _recentPetsLimit = 4;
  static const _lastPage = 10000;
  static const _timeout = Duration(seconds: 15);
  static const _photoLifetime = Duration(minutes: 15);
  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  final SupabaseClient _client;

  void _requireAccount(String accountId) {
    if (_client.auth.currentUser?.id != accountId) {
      throw PetCatalogFailure.session;
    }
  }

  PetCatalogFailure _postgrestFailure(PostgrestException error) =>
      switch (error.code) {
        'PGRST301' ||
        'PGRST302' ||
        'PGRST303' ||
        '401' => PetCatalogFailure.session,
        _ => PetCatalogFailure.retryable,
      };

  @override
  Future<List<CatalogPet>> loadRecentPets({required String accountId}) async {
    _requireAccount(accountId);

    try {
      final rows = await _client
          .from('available_pets')
          .select('''
            id, shelter_id, name, age_group, created_at,
            pet_photos!pet_photos_pet_id_fkey(provider, bucket, object_key)
          ''')
          .order('created_at', ascending: false)
          .order('id', ascending: true)
          .order('sort_order', referencedTable: 'pet_photos', ascending: true)
          .order('id', referencedTable: 'pet_photos', ascending: true)
          .limit(1, referencedTable: 'pet_photos')
          .range(0, _recentPetsLimit - 1)
          .timeout(_timeout);
      _requireAccount(accountId);
      final recent = rows.map((row) {
        final pet = CatalogPetRow.fromResponse(row).toEntity();
        return (
          pet: pet,
          coverPath: catalogCoverPath(row['pet_photos'], pet.id),
        );
      }).toList();
      var covers = const <String, CatalogPetPhoto>{};
      try {
        covers = await _signPhotos([
          for (final entry in recent) ?entry.coverPath,
        ]);
      } on Exception {
        // The cards remain usable when storage is unavailable.
      }
      _requireAccount(accountId);
      return [
        for (final entry in recent)
          entry.pet.copyWith(cover: covers[entry.coverPath]),
      ];
    } on PetCatalogFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw _postgrestFailure(error);
    } on Exception {
      throw PetCatalogFailure.retryable;
    }
  }

  @override
  Future<void> setFavorite({
    required String accountId,
    required String petId,
    required bool isFavorite,
  }) async {
    _requireAccount(accountId);

    try {
      final favorites = _client.from('favorites');
      if (isFavorite) {
        await favorites
            .upsert(
              {'profile_id': accountId, 'pet_id': petId},
              onConflict: 'profile_id,pet_id',
              ignoreDuplicates: true,
            )
            .timeout(_timeout);
      } else {
        await favorites
            .delete()
            .eq('profile_id', accountId)
            .eq('pet_id', petId)
            .timeout(_timeout);
      }
    } on PostgrestException catch (error) {
      throw _postgrestFailure(error);
    } on Exception {
      throw PetCatalogFailure.retryable;
    }
  }

  @override
  Future<FavoritePetsPage> loadFavoritePets({
    required String accountId,
    required int page,
  }) async {
    _requireAccount(accountId);
    if (page < 0) throw PetCatalogFailure.invalidRequest;

    try {
      final offset = page * _pageSize;
      final rows = await _client
          .from('favorites')
          .select('''
            pet_id, created_at,
            pet:pets!favorites_pet_id_fkey(
              id, name, age_group, shelter_id,
              pet_photos(provider, bucket, object_key)
            )
          ''')
          .eq('profile_id', accountId)
          .order('created_at', ascending: false)
          .order('pet_id', ascending: true)
          .order(
            'sort_order',
            referencedTable: 'pet.pet_photos',
            ascending: true,
          )
          .order('id', referencedTable: 'pet.pet_photos', ascending: true)
          .limit(1, referencedTable: 'pet.pet_photos')
          .range(offset, offset + _pageSize)
          .timeout(_timeout);
      _requireAccount(accountId);
      final favorites = rows
          .take(_pageSize)
          .map(FavoritePetRow.fromResponse)
          .toList();
      final visibleIds = [
        for (final row in favorites)
          if (row.pet != null) row.petId,
      ];
      final availableIds = visibleIds.isEmpty
          ? const <String>{}
          : {
              for (final row
                  in await _client
                      .from('available_pets')
                      .select('id')
                      .inFilter('id', visibleIds)
                      .timeout(_timeout))
                if (row['id'] case final String id) id,
            };
      _requireAccount(accountId);
      final paths = [for (final row in favorites) ?row.coverPath];
      var covers = const <String, CatalogPetPhoto>{};
      try {
        covers = await _signPhotos(paths);
      } on Exception {
        // The saved entries remain usable when storage is unavailable.
      }
      _requireAccount(accountId);
      return FavoritePetsPage(
        entries: [
          for (final row in favorites)
            row.toEntity(
              isAvailable: availableIds.contains(row.petId),
              cover: covers[row.coverPath],
            ),
        ],
        hasMore: rows.length > _pageSize,
      );
    } on PetCatalogFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw _postgrestFailure(error);
    } on Exception {
      throw PetCatalogFailure.retryable;
    }
  }

  @override
  Future<PetCatalogPage> loadPage({
    required int page,
    required PetFilterSelection filters,
  }) async {
    try {
      final response = await _client.functions
          .invoke(
            'list-pets',
            body: {
              'scope': 'catalog',
              'page': page,
              'page_size': _pageSize,
              if (filters.ages.isNotEmpty)
                'age_group': [
                  for (final age in PetAge.values)
                    if (filters.ages.contains(age)) age.name,
                ],
              if (filters.sex != PetSex.both) 'sex': filters.sex.name,
              if (filters.housing != PetHousing.both)
                'housing': filters.housing.name,
              if (filters.energy case final energy?) 'energy': energy.name,
              if (filters.goodWithOtherPets) 'good_with_other_pets': true,
              if (filters.health.contains(PetHealth.sterilized))
                'sterilized': true,
              if (filters.health.contains(PetHealth.vaccinated))
                'vaccinations_up_to_date': true,
              if (filters.health.contains(PetHealth.dewormed)) 'dewormed': true,
            },
          )
          .timeout(_timeout);

      if (response.data
          case {
            'pets': final List<Object?> pets,
            'page': final int responsePage,
            'page_size': _pageSize,
            'has_more': final bool hasMore,
          }
          when responsePage == page &&
              pets.length <= _pageSize &&
              (!hasMore || pets.length == _pageSize)) {
        return PetCatalogPage(
          pets: [
            for (final pet in pets) CatalogPetRow.fromResponse(pet).toEntity(),
          ],
          hasMore: hasMore && page < _lastPage,
        );
      }
      throw const FormatException('Invalid catalog page');
    } on FunctionException catch (error) {
      throw switch (error.status) {
        400 => PetCatalogFailure.invalidRequest,
        401 => PetCatalogFailure.session,
        _ => PetCatalogFailure.retryable,
      };
    } on Exception {
      throw PetCatalogFailure.retryable;
    }
  }

  @override
  Future<CatalogPetProfile?> findPet(String petId) async {
    if (!_uuid.hasMatch(petId)) return null;

    try {
      final progress = await _client
          .rpc('adoption_request_readiness', params: {'p_pet_id': petId})
          .timeout(_timeout);
      final adoption = AdoptionRequestReadinessResponse.fromResponse(progress)
          .toEntity();
      const fields =
          '*,viewer_favorites:favorites!favorites_pet_id_fkey(pet_id)';
      var row = await _client
          .from('available_pets')
          .select(fields)
          .eq('id', petId)
          .maybeSingle()
          .timeout(_timeout);
      if (row == null && adoption.requestStatus?.isActive == true) {
        row = await _client
            .from('pets')
            .select(fields)
            .eq('id', petId)
            .maybeSingle()
            .timeout(_timeout);
      }
      if (row == null) return null;

      final favorites = row['viewer_favorites'];
      if (favorites is! List) {
        throw const FormatException('Invalid pet favorite status');
      }
      final pet = CatalogPetRow.fromResponse({
        ...row,
        'is_favorite': favorites.isNotEmpty,
      }).toEntity();
      final shelter = await _loadShelter(pet.shelterId);
      final gallery = await _loadGallery(pet.id);
      return CatalogPetProfile(
        pet: pet,
        shelterName: shelter?.name,
        shelterIdentityVerified: shelter?.identityVerified ?? false,
        gallery: gallery,
        adoption: adoption.requestId == null ? null : adoption,
      );
    } on PostgrestException catch (error) {
      throw switch (error.code) {
        'PGRST301' || 'PGRST303' || '401' => PetCatalogFailure.session,
        _ => PetCatalogFailure.retryable,
      };
    } on Exception {
      throw PetCatalogFailure.retryable;
    }
  }

  Future<({String name, bool identityVerified})?> _loadShelter(
    String shelterId,
  ) async {
    final shelter = await _client
        .rpc<PostgrestList>('list_approved_shelters')
        .eq('id', shelterId)
        .maybeSingle()
        .timeout(_timeout);
    return switch (shelter) {
      {'name': final String name} when name.trim().isNotEmpty => (
        name: name.trim(),
        identityVerified: shelter['identity_verified'] == true,
      ),
      _ => null,
    };
  }

  Future<List<CatalogPetPhoto>> _loadGallery(String petId) async {
    final rows = await _client
        .from('pet_photos')
        .select('object_key')
        .eq('pet_id', petId)
        .eq('provider', 'supabase')
        .eq('bucket', 'pet-photos')
        .order('sort_order', ascending: true)
        .order('id', ascending: true)
        .timeout(_timeout);

    final paths = [
      for (final row in rows)
        if (row case {'object_key': final String path}
            when path.startsWith('$petId/'))
          path,
    ];
    final photos = await _signPhotos(paths);
    return [for (final path in paths) ?photos[path]];
  }

  Future<Map<String, CatalogPetPhoto>> _signPhotos(List<String> paths) async {
    if (paths.isEmpty) return const {};
    final expiresAt = DateTime.now().toUtc().add(_photoLifetime);
    final signed = await _client.storage
        .from('pet-photos')
        .createSignedUrlsResult(paths, _photoLifetime.inSeconds)
        .timeout(_timeout);
    return {
      for (final result in signed)
        if (result case SignedUrlSuccess(:final path, :final signedUrl))
          path: ?parseCatalogPhoto(signedUrl, expiresAt),
    };
  }
}
