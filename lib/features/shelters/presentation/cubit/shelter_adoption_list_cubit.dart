import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/shelter_adoption.dart';
import '../../domain/shelter_adoption_use_cases.dart';

enum ShelterAdoptionListStatus { loading, loaded, unavailable, failed }

final class ShelterAdoptionListState {
  const ShelterAdoptionListState({
    this.filter,
    this.status = ShelterAdoptionListStatus.loading,
    this.adoptions = const [],
    this.refreshFailed = false,
  });

  final ShelterAdoptionFilter? filter;
  final ShelterAdoptionListStatus status;
  final List<ShelterAdoption> adoptions;
  final bool refreshFailed;
}

final class ShelterAdoptionListCubit extends Cubit<ShelterAdoptionListState> {
  ShelterAdoptionListCubit(this._load, this._accountId)
    : super(const ShelterAdoptionListState());

  final LoadShelterAdoptions _load;
  final String _accountId;
  int _readId = 0;

  Future<void> refresh(ShelterAdoptionFilter filter) async {
    if (isClosed) return;
    final readId = ++_readId;
    final previous = state;
    final hadData =
        previous.filter == filter &&
        previous.status == ShelterAdoptionListStatus.loaded;
    final visible = hadData ? previous.adoptions : const <ShelterAdoption>[];
    emit(
      ShelterAdoptionListState(
        filter: filter,
        status: hadData
            ? ShelterAdoptionListStatus.loaded
            : ShelterAdoptionListStatus.loading,
        adoptions: visible,
      ),
    );
    try {
      final adoptions = await _load(_accountId, filter);
      if (isClosed || readId != _readId) return;
      emit(
        ShelterAdoptionListState(
          filter: filter,
          status: adoptions == null
              ? ShelterAdoptionListStatus.unavailable
              : ShelterAdoptionListStatus.loaded,
          adoptions: adoptions ?? const [],
        ),
      );
    } on Exception {
      if (isClosed || readId != _readId) return;
      emit(
        ShelterAdoptionListState(
          filter: filter,
          status: hadData
              ? ShelterAdoptionListStatus.loaded
              : ShelterAdoptionListStatus.failed,
          adoptions: visible,
          refreshFailed: hadData,
        ),
      );
    }
  }
}
