import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/pet_profile_changes.dart';
import '../domain/update_pet_profile.dart';

final class SupabasePetProfileRepository implements PetProfileRepository {
  const SupabasePetProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<bool> update(
    String representativeId,
    String petId,
    PetProfileChanges changes,
  ) async {
    if (_client.auth.currentUser?.id != representativeId) return false;
    final patch = {
      for (final entry in changes.values.entries)
        _columns[entry.key]!: switch (entry.value) {
          final Enum value => value.name,
          final value => value,
        },
    };

    try {
      final row = await _client
          .from('pets')
          .update(patch)
          .eq('id', petId)
          .select('id')
          .maybeSingle()
          .retry(enabled: false);
      if (row == null) return false;
      if (row['id'] == petId) return true;
      throw const PetProfileUpdateUnconfirmed();
    } on PostgrestException catch (error) {
      if (error.code == '406' && _returnedNoRows(error)) return false;
      if (error.code
          case '401' ||
              '403' ||
              '42501' ||
              'PGRST301' ||
              'PGRST302' ||
              'PGRST303') {
        return false;
      }
      if (error.code case final code? when _rejectedWrite.hasMatch(code)) {
        rethrow;
      }
      throw const PetProfileUpdateUnconfirmed();
    } catch (_) {
      throw const PetProfileUpdateUnconfirmed();
    }
  }

  // This SDK can wrap the newer zero-row response as HTTP 406.
  static bool _returnedNoRows(PostgrestException error) {
    try {
      return switch (jsonDecode(error.message)) {
        {'code': 'PGRST116', 'details': 'The result contains 0 rows'} => true,
        _ => false,
      };
    } on FormatException {
      return false;
    }
  }

  static final _rejectedWrite = RegExp(
    r'^(?:22|23|42)[A-Z0-9]{3}$|^(?:400|409|422|PGRST10[0-9])$',
  );

  static const _columns = {
    PetProfileField.name: 'name',
    PetProfileField.description: 'description',
    PetProfileField.ageGroup: 'age_group',
    PetProfileField.sex: 'sex',
    PetProfileField.size: 'size',
    PetProfileField.housing: 'housing',
    PetProfileField.energy: 'energy',
    PetProfileField.sterilized: 'sterilized',
    PetProfileField.vaccinationsUpToDate: 'vaccinations_up_to_date',
    PetProfileField.dewormed: 'dewormed',
    PetProfileField.goodWithOtherPets: 'good_with_other_pets',
    PetProfileField.goodWithPeople: 'good_with_people',
  };
}
