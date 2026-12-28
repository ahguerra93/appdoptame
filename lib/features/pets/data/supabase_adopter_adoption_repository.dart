import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../common/data/adoption_status_wire.dart';
import '../../../common/data/adoption_request_photo.dart';
import '../../../common/domain/adoption_status.dart';
import '../domain/adopter_adoption_repository.dart';
import '../domain/adopter_adoption_request.dart';
import '../domain/adoption_request_readiness.dart';
import 'adopter_adoption_row.dart';
import 'adoption_request_readiness_response.dart';

final class SupabaseAdopterAdoptionRepository
    implements AdopterAdoptionRepository {
  const SupabaseAdopterAdoptionRepository(this._client);

  static const _pageSize = 20;
  static const _timeout = Duration(seconds: 15);

  final SupabaseClient _client;

  @override
  Future<AdopterAdoptionPage> loadActive({
    required String accountId,
    required int page,
  }) async {
    final session = await _getSession(accountId);
    final response = await _client.functions
        .invoke(
          'list-adoption-requests',
          headers: {'Authorization': 'Bearer ${session.accessToken}'},
          body: {
            'scope': 'adopter',
            'statuses': [
              AdoptionStatus.awaitingVerification.wireName,
              AdoptionStatus.pending.wireName,
              AdoptionStatus.inProgress.wireName,
            ],
            'page': page,
            'page_size': _pageSize,
          },
        )
        .timeout(_timeout);
    _requireAccount(accountId);
    final data = response.data;
    if (data is! Map ||
        data['requests'] is! List ||
        data['has_more'] is! bool) {
      throw const FormatException('Invalid adoption request page');
    }
    return AdopterAdoptionPage(
      entries: [
        for (final row in data['requests'] as List)
          _mapRequest(Map<String, dynamic>.from(row as Map)),
      ],
      hasMore: data['has_more'] as bool,
    );
  }

  AdopterAdoptionRequest _mapRequest(Map<String, dynamic> row) {
    final photo = adoptionRequestPhoto(row['pet']);
    return AdopterAdoptionRow.fromResponse(
      row,
    ).toEntity(coverPhotoUrl: photo.url, coverPhotoExpiresAt: photo.expiresAt);
  }

  @override
  Future<AdoptionRequestReadiness> ensure({
    required String accountId,
    required String petId,
  }) async {
    final session = await _getSession(accountId);
    final Object? response = await _client
        .rpc('ensure_adoption_request', params: {'p_pet_id': petId})
        .setHeader('Authorization', 'Bearer ${session.accessToken}')
        .timeout(_timeout);
    _requireAccount(accountId);
    final readiness = AdoptionRequestReadinessResponse.fromResponse(response)
        .toEntity();
    if (readiness.requestId?.trim().isNotEmpty != true ||
        readiness.requestStatus == null) {
      throw const FormatException('Missing ensured adoption request');
    }
    return _withRejectionReason(readiness, accountId, session.accessToken);
  }

  @override
  Future<AdoptionRequestReadiness> loadReadiness({
    required String accountId,
    required String petId,
    String? requestId,
  }) async {
    final session = await _getSession(accountId);
    final Object? response = await _client
        .rpc(
          'adoption_request_readiness',
          params: {'p_pet_id': petId, 'p_request_id': ?requestId},
        )
        .setHeader('Authorization', 'Bearer ${session.accessToken}')
        .timeout(_timeout);
    _requireAccount(accountId);
    final readiness = AdoptionRequestReadinessResponse.fromResponse(response)
        .toEntity();
    return _withRejectionReason(readiness, accountId, session.accessToken);
  }

  Future<AdoptionRequestReadiness> _withRejectionReason(
    AdoptionRequestReadiness readiness,
    String accountId,
    String accessToken,
  ) async {
    if (readiness.requestStatus != AdoptionStatus.rejected ||
        readiness.requestId == null) {
      return readiness;
    }
    final row = await _client
        .from('adoption_requests')
        .select('rejection_reason')
        .eq('id', readiness.requestId!)
        .eq('applicant_id', accountId)
        .setHeader('Authorization', 'Bearer $accessToken')
        .maybeSingle()
        .timeout(_timeout);
    _requireAccount(accountId);
    return readiness.copyWith(
      rejectionReason: row?['rejection_reason'] as String?,
    );
  }

  @override
  Future<String> submit({
    required String accountId,
    required String petId,
    required bool homeVisitConsented,
  }) async {
    final session = await _getSession(accountId);
    final Object? response = await _client
        .rpc(
          'submit_adoption_request',
          params: {
            'p_pet_id': petId,
            'p_home_visit_consented': homeVisitConsented,
          },
        )
        // The RPC infers the applicant from the token, including on retry.
        .setHeader('Authorization', 'Bearer ${session.accessToken}')
        .timeout(_timeout);
    _requireAccount(accountId);
    final row = switch (response) {
      [final single] => single,
      _ => response,
    };
    if (row
        case {
          'id': final String requestId,
          'pet_id': final String returnedPetId,
          'applicant_id': final String applicantId,
        }
        when requestId.trim().isNotEmpty &&
            returnedPetId == petId &&
            applicantId == accountId) {
      return requestId;
    }
    throw const FormatException('Invalid adoption request response');
  }

  Future<Session> _getSession(String accountId) async {
    final session = _requireAccount(accountId);
    if (!session.isExpired) return session;

    await _client.auth.getSession().timeout(_timeout);
    return _requireAccount(accountId);
  }

  Session _requireAccount(String accountId) {
    final session = _client.auth.currentSession;
    if (session == null || session.user.id != accountId) {
      throw const AuthException('Adopter session changed');
    }
    return session;
  }
}
