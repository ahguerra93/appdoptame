import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/shelter_registration_readiness.dart';
import '../domain/shelter_registration_readiness_repository.dart';
import 'shelter_registration_readiness_response.dart';

final class SupabaseShelterRegistrationReadinessRepository
    implements ShelterRegistrationReadinessRepository {
  const SupabaseShelterRegistrationReadinessRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<ShelterRegistrationReadiness> load({String? shelterId}) async {
    final response = await _client.rpc<Object?>(
      'shelter_registration_readiness',
      params: {'p_shelter_id': ?shelterId},
    );
    final readiness = ShelterRegistrationReadinessResponse.fromResponse(
      response,
    ).toEntity();
    final resolvedShelterId = readiness.shelterId;
    if (resolvedShelterId == null ||
        readiness.shelterStatus != ShelterRegistrationStatus.pending ||
        readiness.identityVerified ||
        !readiness.profileCompleted ||
        !readiness.shelterDataCompleted ||
        !readiness.shelterPhotosCompleted) {
      return readiness;
    }

    final submitted = await _client
        .from('identity_verifications')
        .select('id')
        .eq('shelter_id', resolvedShelterId)
        .eq('status', 'pending')
        .limit(1);
    return readiness.copyWith(identityUnderReview: submitted.isNotEmpty);
  }
}
