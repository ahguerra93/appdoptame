import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/shelter_info.dart';

sealed class ShelterInfoState {
  const ShelterInfoState();
}

final class ShelterInfoLoading extends ShelterInfoState {
  const ShelterInfoLoading();
}

final class ShelterInfoFailed extends ShelterInfoState {
  const ShelterInfoFailed();
}

final class ShelterInfoMissing extends ShelterInfoState {
  const ShelterInfoMissing();
}

final class ShelterInfoLoaded extends ShelterInfoState {
  const ShelterInfoLoaded(this.info);
  final ShelterInfo info;
}

final class ShelterInfoCubit extends Cubit<ShelterInfoState> {
  ShelterInfoCubit(this._load, this.accountId)
    : super(const ShelterInfoLoading());
  final LoadShelterInfo _load;
  final String accountId;
  bool _loading = false;

  Future<void> load() async {
    if (_loading || isClosed) return;
    _loading = true;
    emit(const ShelterInfoLoading());
    try {
      final info = await _load(accountId);
      if (!isClosed) {
        emit(
          info == null ? const ShelterInfoMissing() : ShelterInfoLoaded(info),
        );
      }
    } on Exception {
      if (!isClosed) emit(const ShelterInfoFailed());
    } finally {
      _loading = false;
    }
  }
}
