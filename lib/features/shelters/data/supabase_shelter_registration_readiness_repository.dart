import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/shelter_registration_readiness.dart';
import '../domain/shelter_registration_readiness_repository.dart';
import 'shelter_registration_readiness_response.dart';

final class SupabaseShelterRegistrationReadinessRepository
    implements ShelterRegistrationReadinessRepository {
  const SupabaseShelterRegistrationReadinessRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<ShelterRegistrationReadiness> load({
    String? shelterId,
    bool managedOnly = false,
  }) async {
    final response = managedOnly
        ? await _client.rpc<Object?>('managed_shelter_registration_readiness')
        : await _client.rpc<Object?>(
            'shelter_registration_readiness',
            params: {'p_shelter_id': ?shelterId},
          );
    if (managedOnly && response == null) {
      return const ShelterRegistrationReadiness(
        shelterId: null,
        shelterStatus: null,
        profileCompleted: false,
        shelterDataCompleted: false,
        shelterPhotosCompleted: false,
        identityVerified: false,
        registrationComplete: false,
      );
    }
    return ShelterRegistrationReadinessResponse.fromResponse(response)
        .toEntity();
  }
}
