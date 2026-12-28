import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shelters/domain/shelter_registration_use_cases.dart';
import '../../domain/personal_profile.dart';
import '../../domain/personal_profile_use_cases.dart';
import '../../domain/submit_adoption_request.dart';

sealed class CompleteProfileState {
  const CompleteProfileState();
}

final class CompleteProfileLoading extends CompleteProfileState {
  const CompleteProfileLoading();
}

final class CompleteProfileLoadFailed extends CompleteProfileState {
  const CompleteProfileLoadFailed();
}

enum ProfileSaveStatus { idle, saving, profileFailed, adoptionFailed, saved }

final class CompleteProfileReady extends CompleteProfileState {
  const CompleteProfileReady(
    this.profile, {
    this.status = ProfileSaveStatus.idle,
    this.requestId,
  });

  final PersonalProfile profile;
  final ProfileSaveStatus status;
  final String? requestId;
}

typedef CompleteProfileScope = ({
  String accountId,
  String? petId,
  String? shelterId,
});

final class CompleteProfileCubit extends Cubit<CompleteProfileState> {
  CompleteProfileCubit(
    this._load,
    this._save,
    this._submitAdoption,
    this._loadShelterPhone,
    this._scope,
  ) : super(const CompleteProfileLoading());

  final LoadPersonalProfile _load;
  final SavePersonalProfile _save;
  final SubmitAdoptionRequest _submitAdoption;
  final LoadShelterRegistrationPhone _loadShelterPhone;
  final CompleteProfileScope _scope;
  bool _loading = false;

  Future<void> load() async {
    if (isClosed || _loading || state is CompleteProfileReady) return;

    _loading = true;
    emit(const CompleteProfileLoading());
    try {
      var profile = await _load(_scope.accountId);
      if (isClosed) return;
      if (_scope.shelterId case final shelterId?
          when _scope.petId == null &&
              (profile.phone?.trim().isEmpty ?? true)) {
        final shelterPhone = await _loadShelterPhone(
          _scope.accountId,
          shelterId,
        );
        profile = profile.copyWith(phone: shelterPhone);
      }
      if (!isClosed) emit(CompleteProfileReady(profile));
    } on Exception {
      if (!isClosed) emit(const CompleteProfileLoadFailed());
    } finally {
      _loading = false;
    }
  }

  Future<void> save(
    PersonalProfile draft, {
    required bool homeVisitConsented,
  }) async {
    final current = state;
    if (isClosed ||
        current is! CompleteProfileReady ||
        current.status == ProfileSaveStatus.saving) {
      return;
    }

    emit(
      CompleteProfileReady(current.profile, status: ProfileSaveStatus.saving),
    );
    var failureStatus = ProfileSaveStatus.profileFailed;
    try {
      final saved = await _save(
        _scope.accountId,
        draft,
        includeLocation: _scope.petId != null,
      );
      if (isClosed) return;

      String? requestId;
      if (_scope.petId case final petId?) {
        failureStatus = ProfileSaveStatus.adoptionFailed;
        requestId = await _submitAdoption(
          accountId: _scope.accountId,
          petId: petId,
          homeVisitConsented: homeVisitConsented,
        );
      }
      if (!isClosed) {
        emit(
          CompleteProfileReady(
            saved,
            status: ProfileSaveStatus.saved,
            requestId: requestId,
          ),
        );
      }
    } on Exception {
      if (!isClosed) {
        emit(CompleteProfileReady(current.profile, status: failureStatus));
      }
    }
  }
}
