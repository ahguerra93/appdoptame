import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/admin_shelter_request.dart';
import '../../domain/admin_shelter_use_cases.dart';

sealed class AdminShelterListState {
  const AdminShelterListState(this.period);

  final AdminShelterRequestPeriod period;
}

final class AdminShelterListLoading extends AdminShelterListState {
  const AdminShelterListLoading(super.period);
}

final class AdminShelterListLoaded extends AdminShelterListState {
  const AdminShelterListLoaded(
    super.period,
    this.requests, {
    this.refreshFailed = false,
  });

  final List<AdminShelterRequest> requests;
  final bool refreshFailed;
}

final class AdminShelterListFailed extends AdminShelterListState {
  const AdminShelterListFailed(super.period);
}

final class AdminShelterListCubit extends Cubit<AdminShelterListState> {
  AdminShelterListCubit(this._load)
    : super(const AdminShelterListLoading(AdminShelterRequestPeriod.current));

  final LoadAdminShelterRequests _load;
  int _readId = 0;

  Future<void> select(AdminShelterRequestPeriod period) => _read(period);

  Future<void> refresh() => _read(state.period);

  Future<void> _read(AdminShelterRequestPeriod period) async {
    if (isClosed) return;
    final readId = ++_readId;
    final previous = state;
    final visible =
        previous is AdminShelterListLoaded && previous.period == period
        ? previous.requests
        : null;
    if (visible == null) emit(AdminShelterListLoading(period));

    try {
      final requests = await _load(period);
      if (!isClosed && readId == _readId) {
        emit(AdminShelterListLoaded(period, requests));
      }
    } on Exception {
      if (!isClosed && readId == _readId) {
        emit(
          visible == null
              ? AdminShelterListFailed(period)
              : AdminShelterListLoaded(period, visible, refreshFailed: true),
        );
      }
    }
  }
}
