import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/routing/router.dart';
import 'bimba_preview.dart';
import 'pet_attribute_chip.dart';
import 'pet_detail_view.dart';

class PetDetailScreen extends StatefulWidget {
  const PetDetailScreen({super.key});

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  bool _isFavorite = false;

  void _toggleFavorite() => setState(() => _isFavorite = !_isFavorite);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PetDetailView(
      name: BimbaPreview.name,
      shelterName: BimbaPreview.shelter,
      cover: Image.asset(
        BimbaPreview.imageAsset,
        fit: BoxFit.cover,
        alignment: const Alignment(0, -0.25),
        semanticLabel: 'Foto de ${BimbaPreview.name}',
      ),
      coverAction: IconButton.filled(
        key: const Key('petFavoriteButton'),
        tooltip: _isFavorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
        style: IconButton.styleFrom(
          minimumSize: const Size.square(64),
          backgroundColor: scheme.primary,
          foregroundColor: theme.brightness == Brightness.light
              ? scheme.onSurface
              : scheme.onPrimary,
        ),
        iconSize: 30,
        isSelected: _isFavorite,
        onPressed: _toggleFavorite,
        icon: const Icon(Icons.favorite_border_rounded),
        selectedIcon: const Icon(Icons.favorite_rounded),
      ),
      summary: const BimbaSummaryChips(),
      description: BimbaPreview.bio,
      sections: const [
        PetDetailSection(
          title: 'Personalidad',
          chips: [
            PetAttributeChip(
              icon: Icons.sentiment_satisfied_rounded,
              label: BimbaPreview.sociable,
              tone: PetAttributeTone.gold,
              outlined: true,
            ),
            PetAttributeChip(
              icon: Icons.pets_rounded,
              label: BimbaPreview.goodWithPets,
              tone: PetAttributeTone.gold,
              outlined: true,
            ),
          ],
        ),
        PetDetailSection(
          title: 'Estado de salud',
          chips: [
            PetAttributeChip(
              icon: Icons.medical_services_outlined,
              label: BimbaPreview.sterilized,
              tone: PetAttributeTone.green,
              outlined: true,
            ),
            PetAttributeChip(
              icon: Icons.medication_outlined,
              label: BimbaPreview.dewormed,
              tone: PetAttributeTone.green,
              outlined: true,
            ),
          ],
        ),
        PetDetailSection(
          title: 'Nivel de energía',
          chips: [
            PetAttributeChip(
              icon: Icons.bolt_rounded,
              label: BimbaPreview.energy,
              tone: PetAttributeTone.orange,
              outlined: true,
            ),
          ],
        ),
      ],
      onBack: () => Navigator.of(context).pop(),
      actionLabel: 'Adoptar',
      onAction: () => context.pushNamed(AppRoutes.adoptionOverviewName),
    );
  }
}
