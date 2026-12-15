import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/pet_form_page.dart';
import '../../../common/widgets/pet_option_chips.dart';
import '../../../common/widgets/pet_option_heading.dart';
import '../../../common/widgets/pet_segmented_options.dart';
import '../domain/pet_attributes.dart';
import '../domain/pet_catalog_filters.dart';
import 'pet_attribute_labels.dart';

class PetFiltersScreen extends StatefulWidget {
  const PetFiltersScreen({super.key, required this.initialSelection});

  final PetFilterSelection initialSelection;

  @override
  State<PetFiltersScreen> createState() => _PetFiltersScreenState();
}

class _PetFiltersScreenState extends State<PetFiltersScreen> {
  static const _healthIcons = {
    PetHealth.sterilized: Icons.medical_services_rounded,
    PetHealth.vaccinated: Icons.vaccines_outlined,
    PetHealth.dewormed: Icons.medication_outlined,
  };

  late PetHousing _housing = widget.initialSelection.housing;
  late PetSex _sex = widget.initialSelection.sex;
  late final Set<PetAge> _ages = {...widget.initialSelection.ages};
  late bool _goodWithOtherPets = widget.initialSelection.goodWithOtherPets;
  late final Set<PetHealth> _health = {...widget.initialSelection.health};
  late PetEnergy? _energy = widget.initialSelection.energy;

  void _toggle<T>(Set<T> options, T option, bool selected) {
    setState(() {
      if (selected) {
        options.add(option);
      } else {
        options.remove(option);
      }
    });
  }

  void _apply() {
    context.pop(
      PetFilterSelection(
        housing: _housing,
        sex: _sex,
        ages: Set.unmodifiable(_ages),
        goodWithOtherPets: _goodWithOtherPets,
        health: Set.unmodifiable(_health),
        energy: _energy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final blue = PetFormPage.actionColor(context);

    return PetFormPage(
      onBack: () => context.pop(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 36, 20, 24),
        children: [
          const PetFormTitle('Define a la huellita de tus sueños'),
          const SizedBox(height: AppDimens.space32),
          PetSegmentedOptions(
            title: '¿En dónde vivirán? 🏡',
            options: petHousingLabels,
            selection: {_housing},
            color: blue,
            onChanged: (value) => setState(() => _housing = value),
          ),
          const SizedBox(height: AppDimens.space32),
          PetSegmentedOptions(
            title: '¿Con quién eres compatible? 💘',
            options: {
              for (final option in PetSex.values) option: petSexLabels[option]!,
            },
            selection: {_sex},
            color: blue,
            onChanged: (value) => setState(() => _sex = value),
          ),
          const SizedBox(height: AppDimens.space32),
          const PetOptionHeading('¡Elige tu match perfecto!'),
          const SizedBox(height: AppDimens.space24),
          PetOptionChips(
            title: 'Edad ideal:',
            color: isDark ? scheme.primary : AppColors.primaryDark,
            options: PetAge.values,
            labelOf: (option) => petAgeLabels[option]!,
            iconOf: (_) => Icons.cake_outlined,
            selection: _ages,
            onSelected: (option, selected) => _toggle(_ages, option, selected),
          ),
          const SizedBox(height: AppDimens.space32),
          PetOptionChips(
            title: 'Estado de salud:',
            color: const Color(0xFF74BC48),
            options: PetHealth.values,
            labelOf: (option) => petHealthLabels[option]!,
            iconOf: (option) => _healthIcons[option]!,
            selection: _health,
            onSelected: (option, selected) =>
                _toggle(_health, option, selected),
          ),
          const SizedBox(height: AppDimens.space32),
          PetOptionChips(
            title: 'Nivel de energía:',
            color: const Color(0xFFFF7900),
            options: PetEnergy.values.reversed,
            labelOf: (option) => petEnergyLabels[option]!,
            iconOf: (_) => Icons.bolt_rounded,
            selection: {?_energy},
            onSelected: (option, selected) =>
                setState(() => _energy = selected ? option : null),
          ),
          const SizedBox(height: AppDimens.space32),
          PetOptionChips(
            title: 'Datos adicionales',
            color: const Color(0xFFFFAE14),
            options: const [petGoodWithOtherPetsLabel],
            labelOf: (label) => label,
            iconOf: (_) => Icons.pets_rounded,
            selection: {if (_goodWithOtherPets) petGoodWithOtherPetsLabel},
            onSelected: (_, selected) =>
                setState(() => _goodWithOtherPets = selected),
          ),
          const SizedBox(height: AppDimens.space32),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: blue,
              foregroundColor: isDark ? scheme.onPrimary : Colors.white,
            ),
            onPressed: _apply,
            child: const Text(
              'Explorar huellitas',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
