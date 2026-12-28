import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/adoption_request_readiness.dart';
import '../../domain/ensure_adoption_request.dart';

sealed class AdoptionRequestReadinessState {
  const AdoptionRequestReadinessState();
}

final class AdoptionRequestReadinessLoading
    extends AdoptionRequestReadinessState {
  const AdoptionRequestReadinessLoading();
}

final class AdoptionRequestReadinessFailure
    extends AdoptionRequestReadinessState {
  const AdoptionRequestReadinessFailure();
}

final class AdoptionRequestReadinessLoaded
    extends AdoptionRequestReadinessState {
  const AdoptionRequestReadinessLoaded(this.readiness);

  final AdoptionRequestReadiness readiness;
}

typedef AdoptionReadinessScope = ({String accountId, String petId});

final class AdoptionRequestReadinessCubit
    extends Cubit<AdoptionRequestReadinessState> {
  AdoptionRequestReadinessCubit(this._ensure, this._scope)
    : super(const AdoptionRequestReadinessLoading());

  final EnsureAdoptionRequest _ensure;
  final AdoptionReadinessScope _scope;
  bool _loading = false;

  Future<void> load() async {
    if (isClosed || _loading) return;

    _loading = true;
    emit(const AdoptionRequestReadinessLoading());
    try {
      final readiness = await _ensure(
        accountId: _scope.accountId,
        petId: _scope.petId,
      );
      if (isClosed) return;

      emit(AdoptionRequestReadinessLoaded(readiness));
    } on Exception {
      if (!isClosed) emit(const AdoptionRequestReadinessFailure());
    } finally {
      _loading = false;
    }
  }
}
