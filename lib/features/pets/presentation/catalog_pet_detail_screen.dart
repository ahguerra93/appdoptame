import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../common/widgets/signed_pet_photo.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/pet_attributes.dart';
import '../domain/pet_catalog.dart';
import 'cubit/catalog_pet_detail_cubit.dart';
import 'cubit/pet_favorite_actions_cubit.dart';
import 'pet_attribute_chip.dart';
import 'pet_attribute_labels.dart';
import 'pet_catalog_failure_message.dart';
import 'pet_detail_view.dart';
import 'pet_favorite_button.dart';

class CatalogPetDetailScreen extends StatelessWidget {
  const CatalogPetDetailScreen({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context) {
    final accountId = context.select(
      (SessionCubit cubit) => switch (cubit.state) {
        SessionSignedIn(:final account, signingOut: false) => account.id,
        _ => null,
      },
    );
    if (accountId == null) return const SizedBox.shrink();
    final accountGeneration = context.select(
      (PetFavoriteActionsCubit cubit) => cubit.state.accountGeneration,
    );

    return BlocProvider(
      key: ValueKey((accountId, accountGeneration, petId)),
      create: (context) => getIt<CatalogPetDetailCubit>(
        param1: (petId: petId, accountId: accountId),
        param2: context.read<PetFavoriteActionsCubit>(),
      )..refresh(),
      child: _CatalogPetDetail(accountId: accountId),
    );
  }
}

class _CatalogPetDetail extends StatefulWidget {
  const _CatalogPetDetail({required this.accountId});

  final String accountId;

  @override
  State<_CatalogPetDetail> createState() => _CatalogPetDetailState();
}

class _CatalogPetDetailState extends State<_CatalogPetDetail> {
  Future<void> _toggleFavorite() async {
    final failure = await context
        .read<CatalogPetDetailCubit>()
        .toggleFavorite();
    if (!mounted || failure == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          petCatalogFailureMessage(
            failure,
            'No pudimos actualizar tus favoritos. Inténtalo de nuevo.',
          ),
        ),
      ),
    );
  }

  Future<void> _openAdoption(String petId) async {
    final cubit = context.read<CatalogPetDetailCubit>();
    await context.pushNamed(
      AppRoutes.adoptionOverviewName,
      pathParameters: {AppRoutes.petId: petId},
    );
    if (mounted) await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CatalogPetDetailCubit>().state;
    if (state case CatalogPetDetailLoaded(
      :final profile,
      :final savingFavorite,
    )) {
      return PetDetailView(
        name: profile.pet.name,
        shelterName: profile.shelterName,
        shelterIdentityVerified: profile.shelterIdentityVerified,
        cover: _PetGallery(
          accountId: widget.accountId,
          name: profile.pet.name,
          photos: profile.gallery,
        ),
        coverAction: PetFavoriteButton(
          isFavorite: profile.pet.isFavorite,
          onPressed: savingFavorite ? null : _toggleFavorite,
        ),
        summary: _buildSummary(profile.pet),
        description: profile.pet.description,
        sections: _buildSections(profile.pet),
        onBack: context.pop,
        actionLabel: profile.hasActiveAdoptionRequest
            ? 'Ver solicitud'
            : 'Adoptar',
        onAction: () => _openAdoption(profile.pet.id),
      );
    }

    final body = switch (state) {
      CatalogPetDetailLoading() => const CircularProgressIndicator(
        semanticsLabel: 'Cargando ficha',
      ),
      CatalogPetDetailFailed(:final failure) => Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppDimens.space16,
        children: [
          Text(
            petCatalogFailureMessage(
              failure,
              'No pudimos cargar la ficha del perro.',
            ),
          ),
          FilledButton(
            onPressed: context.read<CatalogPetDetailCubit>().refresh,
            child: const Text('Reintentar'),
          ),
        ],
      ),
      _ => const Text('Este perro ya no está disponible para adopción.'),
    };
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: context.pop)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.space16),
          child: body,
        ),
      ),
    );
  }

  Widget _buildSummary(CatalogPet pet) => Wrap(
    spacing: AppDimens.space8,
    runSpacing: AppDimens.space8,
    children: [
      if (petSexLabels[pet.sex] case final sex?)
        PetAttributeChip(
          icon: Icons.pets_rounded,
          label: sex,
          tone: PetAttributeTone.gold,
        ),
      PetAttributeChip(
        icon: Icons.cake_outlined,
        label: petAgeLabels[pet.age]!,
        tone: PetAttributeTone.gold,
      ),
      if (catalogPetSizeLabels[pet.size] case final size?)
        PetAttributeChip(
          icon: Icons.straighten_rounded,
          label: size,
          tone: PetAttributeTone.orange,
        ),
      if (petHousingLabels[pet.housing] case final housing?)
        PetAttributeChip(
          icon: Icons.home_outlined,
          label: housing,
          tone: PetAttributeTone.gold,
        ),
    ],
  );

  static const _temperamentLabels = {
    PetTemperament.playful: 'Juguetón',
    PetTemperament.calm: 'Tranquilo',
    PetTemperament.affectionate: 'Cariñoso',
    PetTemperament.social: 'Sociable',
    PetTemperament.shy: 'Tímido',
    PetTemperament.protective: 'Protector',
    PetTemperament.curious: 'Curioso',
    PetTemperament.independent: 'Independiente',
    PetTemperament.loving: 'Amoroso',
  };

  List<PetDetailSection> _buildSections(CatalogPet pet) {
    final personality = [
      for (final value in pet.temperament)
        _attribute(
          _temperamentLabels[value]!,
          Icons.sentiment_satisfied_rounded,
          PetAttributeTone.gold,
        ),
      if (pet.goodWithPeople case final value?)
        _attribute(
          value ? petGoodWithPeopleLabel : 'No sociable con personas',
          Icons.people_outline_rounded,
          PetAttributeTone.gold,
        ),
      if (pet.goodWithChildren case final value?)
        _attribute(
          value ? 'Convive con niños' : 'No convive con niños',
          Icons.child_care_outlined,
          PetAttributeTone.gold,
        ),
      if (pet.goodWithOtherPets case final value?)
        _attribute(
          value ? petGoodWithOtherPetsLabel : 'No sociable con otras mascotas',
          Icons.pets_rounded,
          PetAttributeTone.gold,
        ),
    ];
    final health = [
      if (pet.sterilized case final value?)
        _attribute(
          value ? petSterilizedLabel : 'Sin esterilizar',
          Icons.medical_services_outlined,
          PetAttributeTone.green,
        ),
      if (pet.vaccinationsUpToDate case final value?)
        _attribute(
          value ? petVaccinatedLabel : 'Vacunas pendientes',
          Icons.vaccines_outlined,
          PetAttributeTone.green,
        ),
      if (pet.dewormed case final value?)
        _attribute(
          value ? petDewormedLabel : 'Sin desparasitar',
          Icons.medication_outlined,
          PetAttributeTone.green,
        ),
    ];

    return [
      if (personality.isNotEmpty)
        PetDetailSection(title: 'Personalidad', chips: personality),
      if (health.isNotEmpty)
        PetDetailSection(title: 'Estado de salud', chips: health),
      if (petEnergyLabels[pet.energy] case final energy?)
        PetDetailSection(
          title: 'Nivel de energía',
          chips: [
            _attribute(energy, Icons.bolt_rounded, PetAttributeTone.orange),
          ],
        ),
    ];
  }

  PetAttributeChip _attribute(
    String label,
    IconData icon,
    PetAttributeTone tone,
  ) => PetAttributeChip(icon: icon, label: label, tone: tone, outlined: true);
}

class _PetGallery extends StatefulWidget {
  const _PetGallery({
    required this.accountId,
    required this.name,
    required this.photos,
  });

  final String accountId;
  final String name;
  final List<CatalogPetPhoto> photos;

  @override
  State<_PetGallery> createState() => _PetGalleryState();
}

class _PetGalleryState extends State<_PetGallery> {
  int _page = 0;

  void _onPageChanged(int page) => setState(() => _page = page);

  Widget _photo(CatalogPetPhoto? photo, String label) => SignedPetPhoto(
    accountId: widget.accountId,
    url: photo?.url,
    expiresAt: photo?.expiresAt,
    semanticLabel: label,
  );

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    if (photos.length < 2) {
      return _photo(photos.firstOrNull, 'Foto de ${widget.name}');
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: photos.length,
          onPageChanged: _onPageChanged,
          itemBuilder: (_, index) => _photo(
            photos[index],
            'Foto ${index + 1} de ${photos.length} de ${widget.name}',
          ),
        ),
        PositionedDirectional(
          start: AppDimens.space24,
          bottom: AppDimens.space24,
          child: Chip(
            label: Text(
              '${_page.clamp(0, photos.length - 1) + 1} / ${photos.length}',
            ),
          ),
        ),
      ],
    );
  }
}
