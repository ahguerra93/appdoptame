import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/load_shelter_cover.dart';

final class ShelterCoverCubit extends Cubit<ShelterCover?> {
  ShelterCoverCubit(this._load, this._accountId) : super(null);

  final LoadShelterCover _load;
  final String _accountId;
  int _requestId = 0;

  Future<void> refresh() async {
    final requestId = ++_requestId;
    try {
      final cover = await _load(_accountId);
      if (!isClosed && requestId == _requestId) emit(cover);
    } on Exception {
      // Keep a usable cover if a refresh fails.
      if (!isClosed &&
          requestId == _requestId &&
          state?.expiresAt.isAfter(DateTime.now()) != true) {
        emit(null);
      }
    }
  }
}
