import 'package:flutter/material.dart';

import '../../../app_colors.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/signed_pet_photo.dart';
import '../domain/pet_catalog.dart';
import 'cubit/favorite_pets_cubit.dart';
import 'favorites_tab_feedback.dart';
import 'pet_attribute_labels.dart';
import 'pet_card_grid.dart';
import 'pet_catalog_failure_message.dart';
import 'preview_card.dart';

class SavedFavoritePetsContent extends StatelessWidget {
  const SavedFavoritePetsContent({
    required this.state,
    required this.pending,
    required this.accountId,
    required this.buttonColor,
    required this.onOpenPet,
    required this.onAdopt,
    required this.onRemovePet,
    required this.onRetry,
    required this.onLoadMore,
    super.key,
  });

  final FavoritePetsState state;
  final Map<String, bool> pending;
  final String accountId;
  final Color buttonColor;
  final ValueChanged<String> onOpenPet;
  final VoidCallback onAdopt;
  final ValueChanged<String> onRemovePet;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case FavoritePetsLoading():
        return const FavoritesTabLoading('Cargando favoritos');
      case FavoritePetsFailed(:final failure):
        return FavoritesTabMessage(
          petCatalogFailureMessage(failure, 'No pudimos cargar tus favoritos.'),
          onRetry: onRetry,
        );
      case FavoritePetsLoaded(
        :final entries,
        :final refreshing,
        :final loadingMore,
        :final hasMore,
        :final refreshFailure,
        :final pageFailure,
      ):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (refreshing)
              const LinearProgressIndicator(
                semanticsLabel: 'Actualizando favoritos',
              ),
            if (entries.isNotEmpty)
              _buildGrid(entries)
            else if (!refreshing && refreshFailure == null)
              const FavoritesTabMessage('Aún no tienes mascotas favoritas.'),
            if (refreshFailure != null)
              FavoritesTabMessage(
                petCatalogFailureMessage(
                  refreshFailure,
                  'No pudimos actualizar tus favoritos.',
                ),
                onRetry: onRetry,
              )
            else if (pageFailure != null)
              FavoritesTabMessage(
                petCatalogFailureMessage(
                  pageFailure,
                  'No pudimos cargar más favoritos.',
                ),
                onRetry: onLoadMore,
              )
            else if (loadingMore)
              const FavoritesTabLoading('Cargando más favoritos')
            else if (hasMore && !refreshing)
              Padding(
                padding: const EdgeInsets.only(top: AppDimens.space16),
                child: Center(
                  child: OutlinedButton(
                    onPressed: onLoadMore,
                    child: const Text('Cargar más'),
                  ),
                ),
              ),
          ],
        );
    }
  }

  Widget _buildGrid(List<FavoritePet> entries) => PetCardGrid(
    pets: entries,
    petId: (entry) => entry.petId,
    buildCard: (entry, imageHeight) => _FavoritePetCard(
      entry: entry,
      accountId: accountId,
      buttonColor: buttonColor,
      imageHeight: imageHeight,
      onOpen: entry.isAvailable ? () => onOpenPet(entry.petId) : null,
      onAdopt: entry.isAvailable ? onAdopt : null,
      onRemove: pending.containsKey(entry.petId)
          ? null
          : () => onRemovePet(entry.petId),
    ),
  );
}

class _FavoritePetCard extends StatelessWidget {
  const _FavoritePetCard({
    required this.entry,
    required this.accountId,
    required this.buttonColor,
    required this.imageHeight,
    required this.onOpen,
    required this.onAdopt,
    required this.onRemove,
  });

  final FavoritePet entry;
  final String accountId;
  final Color buttonColor;
  final double imageHeight;
  final VoidCallback? onOpen;
  final VoidCallback? onAdopt;
  final VoidCallback? onRemove;

  String _savedDate() {
    final date = entry.savedAt.toLocal();
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return 'Guardado el $day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pet = entry.pet;
    final name = pet?.name ?? 'Mascota no disponible';
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: imageHeight,
          child: SignedPetPhoto(
            accountId: accountId,
            url: pet?.cover?.url,
            expiresAt: pet?.cover?.expiresAt,
            semanticLabel: pet == null ? null : 'Foto de $name',
          ),
        ),
        PreviewCardCaption(
          title: name,
          subtitle: pet == null
              ? _savedDate()
              : [
                  petAgeLabels[pet.age]!,
                  if (!entry.isAvailable) 'No disponible para adopción',
                  _savedDate(),
                ].join('\n'),
        ),
      ],
    );

    return PreviewCardSurface(
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (onOpen == null)
                summary
              else
                Semantics(
                  button: true,
                  label: 'Ver detalles de $name',
                  child: InkWell(onTap: onOpen, child: summary),
                ),
              if (onAdopt != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: buttonColor,
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      textStyle: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    onPressed: onAdopt,
                    child: const Text('Adoptar', textAlign: TextAlign.center),
                  ),
                ),
            ],
          ),
          PositionedDirectional(
            top: AppDimens.space8,
            end: AppDimens.space8,
            child: IconButton(
              tooltip: pet == null
                  ? 'Quitar mascota no disponible de favoritos'
                  : 'Quitar a $name de favoritos',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              onPressed: onRemove,
              icon: CircleAvatar(
                radius: 18,
                backgroundColor: onRemove == null
                    ? theme.disabledColor
                    : AppColors.favoriteAccent,
                foregroundColor: Colors.white,
                child: const Icon(Icons.favorite_rounded, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
