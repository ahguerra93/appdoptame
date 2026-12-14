import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/load_shelter_inventory.dart';
import '../../domain/shelter_inventory.dart';

sealed class ShelterInventoryState {
  const ShelterInventoryState();
}

final class ShelterInventoryLoading extends ShelterInventoryState {
  const ShelterInventoryLoading();
}

enum ShelterInventoryRefreshStatus { idle, refreshing, failed }

final class ShelterInventoryLoaded extends ShelterInventoryState {
  const ShelterInventoryLoaded(
    this.inventory, {
    this.refreshStatus = ShelterInventoryRefreshStatus.idle,
  });

  final ShelterInventory inventory;
  final ShelterInventoryRefreshStatus refreshStatus;
}

final class ShelterInventoryUnavailable extends ShelterInventoryState {
  const ShelterInventoryUnavailable();
}

final class ShelterInventoryFailed extends ShelterInventoryState {
  const ShelterInventoryFailed();
}

final class ShelterInventoryCubit extends Cubit<ShelterInventoryState> {
  ShelterInventoryCubit(this._loadInventory, this._representativeId)
    : super(const ShelterInventoryLoading());

  final LoadShelterInventory _loadInventory;
  final String _representativeId;
  Future<void>? _refreshing;
  bool _refreshPending = false;

  Future<void> refresh({bool queueIfBusy = false}) {
    if (isClosed) return Future.value();
    if (_refreshing case final running?) {
      if (queueIfBusy) _refreshPending = true;
      return running;
    }
    return _refreshing = _refreshUntilCurrent().whenComplete(() {
      _refreshing = null;
    });
  }

  Future<void> _refreshUntilCurrent() async {
    do {
      _refreshPending = false;
      await _fetchInventory();
    } while (_refreshPending && !isClosed);
  }

  Future<void> _fetchInventory() async {
    final previous = state;
    if (previous is ShelterInventoryLoaded) {
      if (previous.refreshStatus != ShelterInventoryRefreshStatus.refreshing) {
        emit(
          ShelterInventoryLoaded(
            previous.inventory,
            refreshStatus: ShelterInventoryRefreshStatus.refreshing,
          ),
        );
      }
    } else {
      emit(const ShelterInventoryLoading());
    }
    try {
      final inventory = await _loadInventory(_representativeId);
      if (isClosed) return;
      emit(
        inventory == null
            ? const ShelterInventoryUnavailable()
            : ShelterInventoryLoaded(
                inventory,
                refreshStatus: _refreshPending
                    ? ShelterInventoryRefreshStatus.refreshing
                    : ShelterInventoryRefreshStatus.idle,
              ),
      );
    } on Exception {
      if (isClosed || _refreshPending) return;
      emit(
        previous is ShelterInventoryLoaded
            ? ShelterInventoryLoaded(
                previous.inventory,
                refreshStatus: ShelterInventoryRefreshStatus.failed,
              )
            : const ShelterInventoryFailed(),
      );
    }
  }
}
