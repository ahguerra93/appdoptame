import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/load_shelter_registration_readiness.dart';
import '../../domain/shelter_registration_readiness.dart';

sealed class ShelterRegistrationReadinessState {
  const ShelterRegistrationReadinessState();
}

final class ShelterRegistrationReadinessLoading
    extends ShelterRegistrationReadinessState {
  const ShelterRegistrationReadinessLoading();
}

final class ShelterRegistrationReadinessLoaded
    extends ShelterRegistrationReadinessState {
  const ShelterRegistrationReadinessLoaded(this.readiness);

  final ShelterRegistrationReadiness readiness;
}

final class ShelterRegistrationReadinessFailure
    extends ShelterRegistrationReadinessState {
  const ShelterRegistrationReadinessFailure();
}

final class ShelterRegistrationReadinessCubit
    extends Cubit<ShelterRegistrationReadinessState> {
  ShelterRegistrationReadinessCubit(this._load)
    : super(const ShelterRegistrationReadinessLoading());

  final LoadShelterRegistrationReadiness _load;
  bool _loading = false;

  Future<void> load({String? shelterId, bool managedOnly = false}) async {
    if (isClosed || _loading) return;
    _loading = true;
    emit(const ShelterRegistrationReadinessLoading());
    try {
      final readiness = await _load(
        shelterId: shelterId,
        managedOnly: managedOnly,
      );
      if (!isClosed) emit(ShelterRegistrationReadinessLoaded(readiness));
    } on Exception {
      if (!isClosed) emit(const ShelterRegistrationReadinessFailure());
    } finally {
      _loading = false;
    }
  }
}
