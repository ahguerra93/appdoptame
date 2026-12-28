import 'package:flutter/material.dart';

import '../../../app_colors.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/pet_form_page.dart';
import '../../../common/widgets/pet_option_chips.dart';
import '../../../common/widgets/pet_option_heading.dart';
import '../../../common/widgets/pet_segmented_options.dart';
import '../../pets/domain/pet_attributes.dart';
import '../../pets/presentation/pet_attribute_labels.dart';
import '../domain/pet_submission.dart';
import '../domain/shelter_inventory.dart';

class ShelterDogForm extends StatefulWidget {
  const ShelterDogForm({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.editable,
    required this.busy,
    required this.onBack,
    required this.onSubmit,
    this.initialPet,
    this.footer = const [],
    this.alternateAction,
    this.validateFooter,
  });

  final String title;
  final String actionLabel;
  final bool editable;
  final bool busy;
  final VoidCallback onBack;
  final ValueChanged<PetDetails> onSubmit;
  final ShelterInventoryPet? initialPet;
  final List<Widget> footer;
  final VoidCallback? alternateAction;
  final bool Function()? validateFooter;

  @override
  State<ShelterDogForm> createState() => _ShelterDogFormState();
}

class _ShelterDogFormState extends State<ShelterDogForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initialPet?.name);
  late final _description = TextEditingController(
    text: widget.initialPet?.description,
  );
  late ShelterPetAgeGroup? _age = widget.initialPet?.ageGroup;
  late PetSex? _sex = widget.initialPet?.sex;
  late PetSize? _size = widget.initialPet?.size;
  late PetHousing? _housing = widget.initialPet?.housing;
  late PetEnergy? _energy = widget.initialPet?.energy;
  late bool? _sterilized = widget.initialPet?.sterilized;
  late bool? _vaccinationsUpToDate = widget.initialPet?.vaccinationsUpToDate;
  late bool? _dewormed = widget.initialPet?.dewormed;
  late bool? _goodWithOtherPets = widget.initialPet?.goodWithOtherPets;
  late bool? _goodWithPeople = widget.initialPet?.goodWithPeople;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    final fieldsValid = _formKey.currentState!.validate();
    final footerValid = widget.validateFooter?.call() ?? true;
    if (!fieldsValid || !footerValid) return;
    FocusScope.of(context).unfocus();
    final description = _description.text.trim();
    widget.onSubmit(
      PetDetails(
        name: _name.text.trim(),
        ageGroup: _age!,
        sex: _sex!,
        size: _size!,
        description: description.isEmpty ? null : description,
        housing: _housing,
        energy: _energy,
        sterilized: _sterilized,
        vaccinationsUpToDate: _vaccinationsUpToDate,
        dewormed: _dewormed,
        goodWithOtherPets: _goodWithOtherPets,
        goodWithPeople: _goodWithPeople,
      ),
    );
  }

  void _selectHousing(PetHousing option, bool selected) {
    final selection = <PetHousing>{
      if (_housing == PetHousing.house || _housing == PetHousing.both)
        PetHousing.house,
      if (_housing == PetHousing.apartment || _housing == PetHousing.both)
        PetHousing.apartment,
    };
    if (selected) {
      selection.add(option);
    } else {
      selection.remove(option);
    }
    setState(() {
      _housing = selection.length == 2
          ? PetHousing.both
          : selection.isEmpty
          ? null
          : selection.single;
    });
  }

  @override
  Widget build(BuildContext context) {
    final editable = widget.editable;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final blue = PetFormPage.actionColor(context);
    final onBlue = theme.brightness == Brightness.dark
        ? scheme.onPrimary
        : Colors.white;
    final darkBlue = theme.brightness == Brightness.dark
        ? scheme.primary
        : AppColors.primaryDark;

    return PopScope(
      canPop: !widget.busy,
      child: PetFormPage(
        onBack: widget.busy ? null : widget.onBack,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 36, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppDimens.space24,
              children: [
                PetFormTitle(widget.title),
                TextFormField(
                  controller: _name,
                  enabled: editable,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Escribe el nombre.'
                      : null,
                ),
                TextFormField(
                  controller: _description,
                  enabled: editable,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    alignLabelWithHint: true,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 5,
                ),
                PetOptionChips<PetHousing>(
                  title: 'Vivienda',
                  options: const [PetHousing.house, PetHousing.apartment],
                  labelOf: (housing) => petHousingLabels[housing]!,
                  iconOf: (housing) => housing == PetHousing.house
                      ? Icons.house_outlined
                      : Icons.apartment_rounded,
                  selection: {
                    if (_housing == PetHousing.house ||
                        _housing == PetHousing.both)
                      PetHousing.house,
                    if (_housing == PetHousing.apartment ||
                        _housing == PetHousing.both)
                      PetHousing.apartment,
                  },
                  color: blue,
                  onSelected: editable ? _selectHousing : null,
                ),
                _DogDetailField<PetSex>(
                  label: 'Sexo',
                  options: const {
                    PetSex.male: 'Macho',
                    PetSex.female: 'Hembra',
                  },
                  value: _sex,
                  color: blue,
                  onChanged: editable ? (value) => _sex = value : null,
                ),
                _DogDetailField<ShelterPetAgeGroup>(
                  label: 'Edad',
                  options: const {
                    ShelterPetAgeGroup.puppy: 'Cachorro',
                    ShelterPetAgeGroup.young: 'Joven',
                    ShelterPetAgeGroup.adult: 'Adulto',
                    ShelterPetAgeGroup.senior: 'Senior',
                  },
                  value: _age,
                  color: darkBlue,
                  iconOf: (_) => Icons.cake_outlined,
                  onChanged: editable ? (value) => _age = value : null,
                ),
                _DogDetailField<PetSize>(
                  label: 'Tamaño',
                  options: const {
                    PetSize.small: 'Pequeño',
                    PetSize.medium: 'Mediano',
                    PetSize.large: 'Grande',
                  },
                  value: _size,
                  color: darkBlue,
                  iconOf: (_) => Icons.straighten_rounded,
                  onChanged: editable ? (value) => _size = value : null,
                ),
                _DogDetailSection(
                  title: 'Estado de salud',
                  children: [
                    _DogDetailField.answer(
                      label: petSterilizedLabel,
                      color: const Color(0xFF74BC48),
                      value: _sterilized,
                      onChanged: editable
                          ? (value) => _sterilized = value
                          : null,
                    ),
                    _DogDetailField.answer(
                      label: petVaccinatedLabel,
                      color: const Color(0xFF74BC48),
                      value: _vaccinationsUpToDate,
                      onChanged: editable
                          ? (value) => _vaccinationsUpToDate = value
                          : null,
                    ),
                    _DogDetailField.answer(
                      label: petDewormedLabel,
                      color: const Color(0xFF74BC48),
                      value: _dewormed,
                      onChanged: editable ? (value) => _dewormed = value : null,
                    ),
                  ],
                ),
                _DogDetailField<PetEnergy>(
                  label: 'Nivel de energía',
                  options: {
                    for (final energy in PetEnergy.values.reversed)
                      energy: petEnergyLabels[energy]!,
                    null: 'Sin especificar',
                  },
                  value: _energy,
                  color: const Color(0xFFFF7900),
                  iconOf: (_) => Icons.bolt_rounded,
                  onChanged: editable ? (value) => _energy = value : null,
                ),
                _DogDetailSection(
                  title: 'Datos adicionales',
                  children: [
                    _DogDetailField.answer(
                      label: petGoodWithOtherPetsLabel,
                      color: const Color(0xFFFFAE14),
                      value: _goodWithOtherPets,
                      onChanged: editable
                          ? (value) => _goodWithOtherPets = value
                          : null,
                    ),
                    _DogDetailField.answer(
                      label: petGoodWithPeopleLabel,
                      color: const Color(0xFFFFAE14),
                      value: _goodWithPeople,
                      onChanged: editable
                          ? (value) => _goodWithPeople = value
                          : null,
                    ),
                  ],
                ),
                ...widget.footer,
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: onBlue,
                  ),
                  onPressed:
                      widget.alternateAction ?? (editable ? _submit : null),
                  child: Text(widget.actionLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DogDetailSection extends StatelessWidget {
  const _DogDetailSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppDimens.space16,
    children: [PetOptionHeading(title), ...children],
  );
}

class _DogDetailField<T> extends StatelessWidget {
  const _DogDetailField({
    required this.label,
    required this.options,
    required this.value,
    required this.color,
    required this.onChanged,
    this.iconOf,
    this.isSubheading = false,
  });

  static _DogDetailField<bool> answer({
    required String label,
    required Color color,
    required bool? value,
    required ValueChanged<bool?>? onChanged,
  }) => _DogDetailField<bool>(
    label: label,
    options: const {true: 'Sí', false: 'No', null: 'Sin especificar'},
    value: value,
    color: color,
    iconOf: (answer) => switch (answer) {
      true => Icons.check_rounded,
      false => Icons.close_rounded,
      null => Icons.help_outline_rounded,
    },
    isSubheading: true,
    onChanged: onChanged,
  );

  final String label;
  final Map<T?, String> options;
  final T? value;
  final Color color;
  final ValueChanged<T?>? onChanged;
  final IconData Function(T?)? iconOf;
  final bool isSubheading;

  @override
  Widget build(BuildContext context) => FormField<T>(
    initialValue: value,
    enabled: onChanged != null,
    validator: (value) =>
        options.containsKey(value) ? null : 'Selecciona una opción.',
    builder: _buildOptions,
  );

  Widget _buildOptions(FormFieldState<T> field) {
    final selection = {if (options.containsKey(field.value)) field.value};
    final change = onChanged;
    void select(T? value) {
      field.didChange(value);
      change?.call(value);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimens.space8,
      children: [
        if (iconOf case final optionIcon?)
          PetOptionChips<T?>(
            title: label,
            options: options.keys,
            labelOf: (value) => options[value]!,
            iconOf: optionIcon,
            selection: selection,
            color: color,
            onSelected: change == null
                ? null
                : (value, selected) {
                    if (selected) select(value);
                  },
            isSubheading: isSubheading,
          )
        else
          PetSegmentedOptions<T?>(
            title: label,
            options: options,
            selection: selection,
            color: color,
            onChanged: change == null ? null : select,
          ),
        if (field.errorText case final message?)
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              style: TextStyle(
                color: Theme.of(field.context).colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}
