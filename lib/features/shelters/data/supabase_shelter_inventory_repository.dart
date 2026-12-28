import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/shelter_inventory.dart';
import '../domain/shelter_inventory_repository.dart';
import 'managed_shelter_lookup.dart';
import 'shelter_inventory_page.dart';
import 'shelter_inventory_pet_row.dart';

final class SupabaseShelterInventoryRepository
    implements ShelterInventoryRepository {
  const SupabaseShelterInventoryRepository(this._client);

  static const _pageSize = 50;
  static const _lastPage = 10000;

  final SupabaseClient _client;

  @override
  Future<ShelterInventory?> load(String representativeId) async {
    final shelter = await findManagedShelter(
      _client,
      representativeId,
      includeIdentity: true,
    );

    if (shelter == null) return null;
    if (shelter case {'id': final String id, 'name': final String name}) {
      final pets = <ShelterInventoryPet>[];
      for (var page = 0; page <= _lastPage; page++) {
        final FunctionResponse response;
        try {
          response = await _client.functions.invoke(
            'list-pets',
            body: {
              'scope': 'shelter',
              'shelter_id': id,
              'listing_status': ShelterInventoryPetRow.listingStatuses,
              'page': page,
              'page_size': _pageSize,
            },
          );
        } on FunctionException catch (error) {
          if (error.details case {'error': 'shelter_access_denied'}
              when error.status == 403) {
            return null;
          }
          rethrow;
        }

        final inventoryPage = ShelterInventoryPage.fromResponse(
          response.data,
          expectedPage: page,
          expectedPageSize: _pageSize,
        );
        pets.addAll(inventoryPage.pets.map((pet) => pet.toEntity()));
        if (!inventoryPage.hasMore) {
          return ShelterInventory(
            shelterName: name,
            identityVerified: shelter['identity_verified'] == true,
            pets: pets,
          );
        }
      }
      throw const FormatException('Shelter inventory exceeds pagination limit');
    }
    throw const FormatException('Invalid shelter inventory');
  }
}
