import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/app_dimens.dart';
import '../../../common/widgets/shelter_name.dart';
import '../domain/shelter_inventory.dart';
import 'cubit/shelter_inventory_cubit.dart';
import 'shelter_pet_cover.dart';

class ShelterInventoryView extends StatefulWidget {
  const ShelterInventoryView({
    super.key,
    required this.accountId,
    required this.onRefresh,
    required this.onPetSelected,
  });

  final String accountId;
  final Future<void> Function() onRefresh;
  final void Function(ShelterInventoryPet, ShelterInventory) onPetSelected;

  @override
  State<ShelterInventoryView> createState() => _ShelterInventoryViewState();
}

class _ShelterInventoryViewState extends State<ShelterInventoryView> {
  Timer? _coverRefresh;
  bool _retriedExpiredCovers = false;

  @override
  void initState() {
    super.initState();
    _scheduleCoverRefresh(context.read<ShelterInventoryCubit>().state);
  }

  @override
  void dispose() {
    _coverRefresh?.cancel();
    super.dispose();
  }

  void _scheduleCoverRefresh(ShelterInventoryState state) {
    _coverRefresh?.cancel();
    if (state is! ShelterInventoryLoaded) return;

    final now = DateTime.now();
    DateTime? nextExpiry;
    var hasExpiredCover = false;
    for (final pet in state.inventory.pets) {
      final expiry = pet.coverPhoto?.expiresAt;
      if (expiry == null) continue;
      if (!expiry.isAfter(now)) {
        hasExpiredCover = true;
      } else if (nextExpiry == null || expiry.isBefore(nextExpiry)) {
        nextExpiry = expiry;
      }
    }

    // A stale response or clock mismatch must not trigger a refresh loop.
    if (hasExpiredCover && !_retriedExpiredCovers) {
      _retriedExpiredCovers = true;
      _coverRefresh = Timer(Duration.zero, _refreshCovers);
    } else if (nextExpiry != null) {
      _coverRefresh = Timer(nextExpiry.difference(now), _refreshCovers);
    }
    if (!hasExpiredCover) _retriedExpiredCovers = false;
  }

  void _refreshCovers() => unawaited(widget.onRefresh());

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ShelterInventoryCubit, ShelterInventoryState>(
      listenWhen: (_, state) =>
          state is! ShelterInventoryLoaded ||
          state.refreshStatus == ShelterInventoryRefreshStatus.idle,
      listener: (_, state) => _scheduleCoverRefresh(state),
      builder: (context, state) => switch (state) {
        ShelterInventoryLoading() => const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: CircularProgressIndicator(semanticsLabel: 'Cargando perros'),
          ),
        ),
        ShelterInventoryLoaded(:final inventory) => _InventoryList(
          accountId: widget.accountId,
          inventory: inventory,
          onPetSelected: widget.onPetSelected,
        ),
        ShelterInventoryUnavailable() => _InventoryMessage(
          message: 'No tienes un refugio con el registro completo.',
          onRetry: widget.onRefresh,
        ),
        ShelterInventoryFailed() => _InventoryMessage(
          message: 'No pudimos cargar los perros del refugio.',
          onRetry: widget.onRefresh,
        ),
      },
    );
  }
}

class _InventoryList extends StatelessWidget {
  const _InventoryList({
    required this.accountId,
    required this.inventory,
    required this.onPetSelected,
  });

  final String accountId;
  final ShelterInventory inventory;
  final void Function(ShelterInventoryPet, ShelterInventory) onPetSelected;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.all(AppDimens.space16),
    sliver: SliverList.builder(
      itemCount: inventory.pets.isEmpty ? 2 : inventory.pets.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Semantics(
            header: true,
            child: ShelterName(
              inventory.shelterName,
              verified: inventory.identityVerified,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          );
        }
        if (inventory.pets.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: AppDimens.space16),
            child: Text('No hay perros en el refugio.'),
          );
        }

        final pet = inventory.pets[index - 1];
        final age = switch (pet.ageGroup) {
          ShelterPetAgeGroup.puppy => 'Cachorro',
          ShelterPetAgeGroup.young => 'Joven',
          ShelterPetAgeGroup.adult => 'Adulto',
          ShelterPetAgeGroup.senior => 'Senior',
        };
        final status = switch (pet.status) {
          ShelterPetListingStatus.listed => 'Publicado',
          ShelterPetListingStatus.draft => 'Borrador',
        };
        return ListTile(
          key: ValueKey(pet.id),
          contentPadding: EdgeInsets.zero,
          leading: ExcludeSemantics(
            child: SizedBox.square(
              dimension: 48,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radius8),
                child: ShelterPetCover(
                  accountId: accountId,
                  photo: pet.coverPhoto,
                ),
              ),
            ),
          ),
          onTap: () => onPetSelected(pet, inventory),
          title: Text(pet.name),
          subtitle: Text('$age · $status'),
        );
      },
    ),
  );
}

class _InventoryMessage extends StatelessWidget {
  const _InventoryMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.all(AppDimens.space16),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppDimens.space16),
          FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    ),
  );
}
