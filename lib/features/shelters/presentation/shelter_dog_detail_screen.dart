import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../../pets/domain/pet_attributes.dart';
import '../../pets/presentation/pet_attribute_chip.dart';
import '../../pets/presentation/pet_attribute_labels.dart';
import '../../pets/presentation/pet_detail_view.dart';
import '../domain/shelter_inventory.dart';
import 'cubit/shelter_inventory_cubit.dart';
import 'shelter_pet_cover.dart';

class ShelterDogDetailPreview {
  const ShelterDogDetailPreview({
    required this.accountId,
    required this.pet,
    required this.shelterName,
    this.shelterIdentityVerified = false,
  });

  final String accountId;
  final ShelterInventoryPet pet;
  final String shelterName;
  final bool shelterIdentityVerified;
}

class ShelterDogDetailScreen extends StatelessWidget {
  const ShelterDogDetailScreen({super.key, required this.petId, this.preview});

  final String petId;
  final ShelterDogDetailPreview? preview;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    if (session is! SessionSignedIn ||
        session.access?.allows(AccountPermission.manageShelters) != true) {
      return const SizedBox.shrink();
    }

    final accountId = session.account.id;
    final preview = this.preview;
    if (preview != null &&
        preview.accountId == accountId &&
        preview.pet.id == petId) {
      return _DogProfile(
        accountId: accountId,
        pet: preview.pet,
        shelterName: preview.shelterName,
        shelterIdentityVerified: preview.shelterIdentityVerified,
      );
    }

    return BlocProvider(
      key: ValueKey((accountId, petId)),
      create: (_) => getIt<ShelterInventoryCubit>(param1: accountId)..refresh(),
      child: _DogDetailLoader(accountId: accountId, petId: petId),
    );
  }
}

class _DogDetailLoader extends StatelessWidget {
  const _DogDetailLoader({required this.accountId, required this.petId});

  final String accountId;
  final String petId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShelterInventoryCubit>().state;
    if (state case ShelterInventoryLoaded(:final inventory)) {
      for (final pet in inventory.pets) {
        if (pet.id == petId) {
          return _DogProfile(
            accountId: accountId,
            pet: pet,
            shelterName: inventory.shelterName,
            shelterIdentityVerified: inventory.identityVerified,
          );
        }
      }
    }

    final body = switch (state) {
      ShelterInventoryLoading() => const CircularProgressIndicator(
        semanticsLabel: 'Cargando ficha',
      ),
      ShelterInventoryFailed() => Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppDimens.space16,
        children: [
          const Text('No pudimos cargar la ficha del perro.'),
          FilledButton(
            onPressed: () => context.read<ShelterInventoryCubit>().refresh(),
            child: const Text('Reintentar'),
          ),
        ],
      ),
      _ => const Text('La ficha del perro no está disponible.'),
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
}

class _DogProfile extends StatelessWidget {
  const _DogProfile({
    required this.accountId,
    required this.pet,
    required this.shelterName,
    this.shelterIdentityVerified = false,
  });

  final String accountId;
  final ShelterInventoryPet pet;
  final String shelterName;
  final bool shelterIdentityVerified;

  static const _ageLabels = {
    ShelterPetAgeGroup.puppy: 'Cachorro',
    ShelterPetAgeGroup.young: 'Joven',
    ShelterPetAgeGroup.adult: 'Adulto',
    ShelterPetAgeGroup.senior: 'Senior',
  };

  static const _sizeLabels = {
    PetSize.small: 'Pequeño',
    PetSize.medium: 'Mediano',
    PetSize.large: 'Grande',
  };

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

  List<Widget> _healthChips() {
    return [
      if (pet.sterilized case final sterilized?)
        PetAttributeChip(
          icon: Icons.medical_services_outlined,
          label: sterilized ? petSterilizedLabel : 'Sin esterilizar',
          tone: PetAttributeTone.green,
          outlined: true,
        ),
      if (pet.vaccinationsUpToDate case final vaccinated?)
        PetAttributeChip(
          icon: Icons.vaccines_outlined,
          label: vaccinated ? petVaccinatedLabel : 'Vacunas pendientes',
          tone: PetAttributeTone.green,
          outlined: true,
        ),
      if (pet.dewormed case final dewormed?)
        PetAttributeChip(
          icon: Icons.medication_outlined,
          label: dewormed ? petDewormedLabel : 'Sin desparasitar',
          tone: PetAttributeTone.green,
          outlined: true,
        ),
    ];
  }

  List<Widget> _personalityChips() {
    return [
      for (final temperament in pet.temperament)
        PetAttributeChip(
          icon: Icons.sentiment_satisfied_rounded,
          label: _temperamentLabels[temperament]!,
          tone: PetAttributeTone.gold,
          outlined: true,
        ),
      if (pet.goodWithPeople case final goodWithPeople?)
        PetAttributeChip(
          icon: Icons.person_outline,
          label: goodWithPeople
              ? petGoodWithPeopleLabel
              : 'No sociable con personas',
          tone: PetAttributeTone.gold,
          outlined: true,
        ),
      if (pet.goodWithChildren case final goodWithChildren?)
        PetAttributeChip(
          icon: Icons.child_care_outlined,
          label: goodWithChildren
              ? 'Convive con niños'
              : 'No convive con niños',
          tone: PetAttributeTone.gold,
          outlined: true,
        ),
      if (pet.goodWithOtherPets case final goodWithPets?)
        PetAttributeChip(
          icon: Icons.pets_rounded,
          label: goodWithPets
              ? petGoodWithOtherPetsLabel
              : 'No sociable con otras mascotas',
          tone: PetAttributeTone.gold,
          outlined: true,
        ),
    ];
  }

  void _edit(BuildContext context) {
    context.pushNamed(
      AppRoutes.shelterEditDogName,
      pathParameters: {AppRoutes.shelterPetId: pet.id},
    );
  }

  Widget _buildSummary() => Wrap(
    spacing: AppDimens.space8,
    runSpacing: AppDimens.space8,
    children: [
      if (pet.sex case final sex?)
        PetAttributeChip(
          icon: sex == PetSex.female
              ? Icons.female_rounded
              : Icons.male_rounded,
          label: sex == PetSex.female ? 'Hembra' : 'Macho',
          tone: PetAttributeTone.gold,
        ),
      PetAttributeChip(
        icon: Icons.cake_outlined,
        label: _ageLabels[pet.ageGroup]!,
        tone: PetAttributeTone.gold,
      ),
      if (_sizeLabels[pet.size] case final size?)
        PetAttributeChip(
          icon: Icons.pets_rounded,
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

  @override
  Widget build(BuildContext context) {
    final personality = _personalityChips();
    final health = _healthChips();
    return PetDetailView(
      name: pet.name,
      shelterName: shelterName,
      shelterIdentityVerified: shelterIdentityVerified,
      cover: ShelterPetCover(
        accountId: accountId,
        photo: pet.coverPhoto,
        semanticLabel: 'Foto de ${pet.name}',
      ),
      summary: _buildSummary(),
      description: pet.description,
      sections: [
        if (personality.isNotEmpty)
          PetDetailSection(title: 'Personalidad', chips: personality),
        if (health.isNotEmpty)
          PetDetailSection(title: 'Estado de salud', chips: health),
        if (petEnergyLabels[pet.energy] case final energy?)
          PetDetailSection(
            title: 'Nivel de energía',
            chips: [
              PetAttributeChip(
                icon: Icons.bolt_rounded,
                label: energy,
                tone: PetAttributeTone.orange,
                outlined: true,
              ),
            ],
          ),
      ],
      onBack: context.pop,
      actionLabel: 'Editar',
      onAction: () => _edit(context),
    );
  }
}
