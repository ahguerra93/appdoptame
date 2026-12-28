import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/load_shelter_inventory.dart';
import '../../domain/pet_profile_changes.dart';
import '../../domain/pet_submission.dart';
import '../../domain/shelter_inventory.dart';
import '../../domain/update_pet_profile.dart';

sealed class EditPetState {
  const EditPetState();
}

final class EditPetLoading extends EditPetState {
  const EditPetLoading();
}

final class EditPetLoadFailed extends EditPetState {
  const EditPetLoadFailed();
}

final class EditPetUnavailable extends EditPetState {
  const EditPetUnavailable();
}

final class EditPetSubmitted extends EditPetState {
  const EditPetSubmitted({required this.changed});

  final bool changed;
}

enum EditPetStatus { editing, saving, verifying, failed, verificationFailed }

final class EditPetFormReady extends EditPetState {
  const EditPetFormReady(this.pet, [this.status = EditPetStatus.editing]);

  final ShelterInventoryPet pet;
  final EditPetStatus status;
}

final class EditPetCubit extends Cubit<EditPetState> {
  EditPetCubit(
    this._loadInventory,
    this._updateProfile,
    this._representativeId,
    this._petId,
  ) : super(const EditPetLoading());

  final LoadShelterInventory _loadInventory;
  final UpdatePetProfile _updateProfile;
  final String _representativeId;
  final String _petId;
  PetProfileChanges? _pendingChanges;

  Future<ShelterInventoryPet?> _loadPet() async {
    final inventory = await _loadInventory(_representativeId);
    return inventory?.pets.where((pet) => pet.id == _petId).firstOrNull;
  }

  Future<void> load() async {
    emit(const EditPetLoading());
    try {
      final pet = await _loadPet();
      if (isClosed) return;
      emit(pet == null ? const EditPetUnavailable() : EditPetFormReady(pet));
    } on Exception {
      if (!isClosed) emit(const EditPetLoadFailed());
    }
  }

  Future<void> submit(PetDetails details) async {
    final current = state;
    if (current is! EditPetFormReady ||
        (current.status != EditPetStatus.editing &&
            current.status != EditPetStatus.failed)) {
      return;
    }

    final changes = PetProfileChanges.between(current.pet, details);
    emit(EditPetFormReady(current.pet, EditPetStatus.saving));
    try {
      final updated = await _updateProfile(_representativeId, _petId, changes);
      if (isClosed) return;
      emit(
        updated
            ? EditPetSubmitted(changed: changes.values.isNotEmpty)
            : const EditPetUnavailable(),
      );
    } on PetProfileUpdateUnconfirmed {
      if (isClosed) return;
      _pendingChanges = changes;
      await _verify(current.pet, changes);
    } on Exception {
      if (!isClosed) emit(EditPetFormReady(current.pet, EditPetStatus.failed));
    }
  }

  Future<void> retryVerification() async {
    final changes = _pendingChanges;
    if (state
        case EditPetFormReady(
          :final pet,
          status: EditPetStatus.verificationFailed,
        )
        when changes != null) {
      await _verify(pet, changes);
    }
  }

  Future<void> _verify(
    ShelterInventoryPet original,
    PetProfileChanges changes,
  ) async {
    emit(EditPetFormReady(original, EditPetStatus.verifying));
    try {
      final saved = await _loadPet();
      if (isClosed) return;
      _pendingChanges = null;
      emit(switch (saved) {
        null => const EditPetUnavailable(),
        _ when changes.matches(saved) => const EditPetSubmitted(changed: true),
        _ => EditPetFormReady(original, EditPetStatus.failed),
      });
    } on Exception {
      if (!isClosed) {
        emit(EditPetFormReady(original, EditPetStatus.verificationFailed));
      }
    }
  }
}
