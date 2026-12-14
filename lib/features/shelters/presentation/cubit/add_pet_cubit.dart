import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/create_pet_use_case.dart';
import '../../domain/pet_creation_repository.dart';
import '../../domain/pet_submission.dart';

sealed class AddPetState {
  const AddPetState();
}

final class AddPetEditing extends AddPetState {
  const AddPetEditing();
}

final class AddPetSaving extends AddPetState {
  const AddPetSaving(this.stage);

  final PetCreationStage stage;
}

enum AddPetError {
  unavailableShelter,
  draftRejected,
  unknownDraft,
  resumeDraft,
}

final class AddPetFailed extends AddPetState {
  const AddPetFailed(this.error);

  final AddPetError error;
}

final class AddPetPublished extends AddPetState {
  const AddPetPublished();
}

final class AddPetCubit extends Cubit<AddPetState> {
  AddPetCubit(this._createPet, this._representativeId)
    : super(const AddPetEditing());

  final CreatePetUseCase _createPet;
  final String _representativeId;
  PetCreationAttempt? _attempt;

  Future<void> submit(PetDetails details, List<PetPhoto> photos) async {
    if (state is! AddPetEditing && state is! AddPetFailed) {
      return;
    }
    if (_attempt != null) return;
    _attempt = PetCreationAttempt(
      representativeId: _representativeId,
      details: details,
      photos: photos,
    );
    await _save(_attempt!);
  }

  Future<void> retry() async {
    final attempt = _attempt;
    if (state case AddPetFailed(error: AddPetError.resumeDraft)
        when attempt != null) {
      await _save(attempt);
    }
  }

  Future<void> _save(PetCreationAttempt attempt) async {
    try {
      final published = await _createPet(
        attempt,
        onStage: (stage) => emit(AddPetSaving(stage)),
        isCancelled: () => isClosed,
      );
      if (published && !isClosed) emit(const AddPetPublished());
    } on DraftOutcomeUnknown {
      if (!isClosed) emit(const AddPetFailed(AddPetError.unknownDraft));
    } on ApprovedShelterUnavailable {
      _attempt = null;
      if (!isClosed) emit(const AddPetFailed(AddPetError.unavailableShelter));
    } catch (error, stackTrace) {
      if (attempt.hasDraft) {
        if (!isClosed) emit(const AddPetFailed(AddPetError.resumeDraft));
      } else {
        _attempt = null;
        if (!isClosed) emit(const AddPetFailed(AddPetError.draftRejected));
      }
      if (!isClosed) addError(error, stackTrace);
    }
  }
}
