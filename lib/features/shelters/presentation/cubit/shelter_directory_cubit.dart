import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/load_shelter_directory.dart';
import '../../domain/shelter_directory_entry.dart';

sealed class ShelterDirectoryState {
  const ShelterDirectoryState();
}

final class ShelterDirectoryLoading extends ShelterDirectoryState {
  const ShelterDirectoryLoading();
}

final class ShelterDirectoryLoaded extends ShelterDirectoryState {
  const ShelterDirectoryLoaded(this.shelters);

  final List<ShelterDirectoryEntry> shelters;
}

final class ShelterDirectoryFailure extends ShelterDirectoryState {
  const ShelterDirectoryFailure();
}

final class ShelterDirectoryCubit extends Cubit<ShelterDirectoryState> {
  ShelterDirectoryCubit(this._load) : super(const ShelterDirectoryLoading());

  final LoadShelterDirectory _load;
  bool _loading = false;

  Future<void> load() async {
    if (isClosed || _loading) return;
    _loading = true;
    emit(const ShelterDirectoryLoading());
    try {
      final shelters = await _load();
      if (!isClosed) emit(ShelterDirectoryLoaded(shelters));
    } on Exception {
      if (!isClosed) emit(const ShelterDirectoryFailure());
    } finally {
      _loading = false;
    }
  }
}
