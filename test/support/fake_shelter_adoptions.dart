import 'package:appdoptame/common/domain/adoption_status.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption_repository.dart';

class FakeShelterAdoptionRepository implements ShelterAdoptionRepository {
  FakeShelterAdoptionRepository({
    this.accountId = 'test-user',
    List<ShelterAdoption> adoptions = const [],
  }) : adoptions = {for (final adoption in adoptions) adoption.id: adoption};

  final String accountId;
  final Map<String, ShelterAdoption> adoptions;
  Future<List<ShelterAdoption>?> Function(String, ShelterAdoptionFilter)?
  onLoad;
  Future<void> Function(String, ShelterAdoptionDecision)? onDecision;
  final decisions = <(String, ShelterAdoptionDecision)>[];

  @override
  Future<List<ShelterAdoption>?> load(
    String representativeId,
    ShelterAdoptionFilter filter,
  ) async {
    if (onLoad case final load?) return load(representativeId, filter);
    if (representativeId != accountId) return null;
    return adoptions.values.where((adoption) {
      return adoption.status == AdoptionStatus.inProgress ||
          (filter == ShelterAdoptionFilter.active &&
              adoption.status == AdoptionStatus.pending);
    }).toList();
  }

  @override
  Future<ShelterAdoptionLookup> find(
    String representativeId,
    String requestId,
  ) async {
    if (representativeId != accountId) {
      return const ShelterAdoptionAccessUnavailable();
    }
    final adoption = adoptions[requestId];
    return adoption == null
        ? const ShelterAdoptionNotFound()
        : ShelterAdoptionFound(adoption);
  }

  @override
  Future<void> decide(
    String requestId,
    ShelterAdoptionDecision decision, {
    String? reason,
    bool identityRelated = false,
  }) async {
    decisions.add((requestId, decision));
    if (onDecision case final decide?) await decide(requestId, decision);
    final adoption = adoptions[requestId]!;
    adoptions[requestId] = adoption.copyWith(
      status: switch (decision) {
        ShelterAdoptionDecision.approve => AdoptionStatus.inProgress,
        ShelterAdoptionDecision.reject => AdoptionStatus.rejected,
        ShelterAdoptionDecision.complete => AdoptionStatus.completed,
      },
    );
  }
}
