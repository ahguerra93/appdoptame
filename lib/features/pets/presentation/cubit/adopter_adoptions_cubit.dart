import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/adopter_adoption_request.dart';
import '../../domain/load_active_adoption_requests.dart';

part 'adopter_adoptions_cubit.freezed.dart';

enum AdopterAdoptionLoadStatus {
  idle,
  refreshing,
  loadingMore,
  refreshFailed,
  pageFailed,
}

sealed class AdopterAdoptionsState {
  const AdopterAdoptionsState();
}

final class AdopterAdoptionsLoading extends AdopterAdoptionsState {
  const AdopterAdoptionsLoading();
}

final class AdopterAdoptionsFailed extends AdopterAdoptionsState {
  const AdopterAdoptionsFailed();
}

@freezed
abstract class AdopterAdoptionsLoaded extends AdopterAdoptionsState
    with _$AdopterAdoptionsLoaded {
  const AdopterAdoptionsLoaded._();

  const factory AdopterAdoptionsLoaded({
    required List<AdopterAdoptionRequest> entries,
    required bool hasMore,
    @Default(AdopterAdoptionLoadStatus.idle) AdopterAdoptionLoadStatus status,
  }) = _AdopterAdoptionsLoaded;
}

final class AdopterAdoptionsCubit extends Cubit<AdopterAdoptionsState> {
  AdopterAdoptionsCubit(this._load, this._accountId)
    : super(const AdopterAdoptionsLoading());

  final LoadActiveAdoptionRequests _load;
  final String _accountId;
  int _generation = 0;
  int _nextPage = 0;
  bool _active = false;

  Future<void> setActive(bool active) async {
    if (isClosed || active == _active) return;
    _active = active;
    if (active) await refresh();
  }

  Future<void> refresh() async {
    if (isClosed) return;
    final generation = ++_generation;
    final previous = state;
    emit(
      previous is AdopterAdoptionsLoaded
          ? previous.copyWith(status: AdopterAdoptionLoadStatus.refreshing)
          : const AdopterAdoptionsLoading(),
    );
    try {
      final response = await _load(accountId: _accountId, page: 0);
      if (!_isCurrent(generation)) return;
      _nextPage = 1;
      emit(
        AdopterAdoptionsLoaded(
          entries: response.entries,
          hasMore: response.hasMore,
        ),
      );
    } on Exception {
      if (!_isCurrent(generation)) return;
      emit(
        previous is AdopterAdoptionsLoaded
            ? previous.copyWith(status: AdopterAdoptionLoadStatus.refreshFailed)
            : const AdopterAdoptionsFailed(),
      );
    }
  }

  Future<void> loadNextPage() async {
    final current = state;
    if (isClosed || current is! AdopterAdoptionsLoaded || !current.hasMore) {
      return;
    }
    if (current.status != AdopterAdoptionLoadStatus.idle &&
        current.status != AdopterAdoptionLoadStatus.pageFailed) {
      return;
    }
    final generation = _generation;
    emit(current.copyWith(status: AdopterAdoptionLoadStatus.loadingMore));
    try {
      final response = await _load(accountId: _accountId, page: _nextPage);
      if (!_isCurrent(generation)) return;
      final seen = {for (final entry in current.entries) entry.id};
      _nextPage++;
      emit(
        AdopterAdoptionsLoaded(
          entries: [
            ...current.entries,
            for (final entry in response.entries)
              if (seen.add(entry.id)) entry,
          ],
          hasMore: response.hasMore,
        ),
      );
    } on Exception {
      if (!_isCurrent(generation)) return;
      emit(current.copyWith(status: AdopterAdoptionLoadStatus.pageFailed));
    }
  }

  bool _isCurrent(int generation) => !isClosed && generation == _generation;
}
