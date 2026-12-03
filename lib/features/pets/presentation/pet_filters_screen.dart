import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';

enum PetHousing {
  house('Casa'),
  apartment('Departamento'),
  both('Casa y departamento');

  const PetHousing(this.label);
  final String label;
}

enum PetSex {
  male('Macho'),
  female('Hembra'),
  both('Ambos');

  const PetSex(this.label);
  final String label;
}

abstract interface class _ChipOption {
  String get label;
  IconData get icon;
}

enum PetAge implements _ChipOption {
  puppy('Cachorro'),
  adult('Adulto'),
  senior('Senior'),
  young('Joven');

  const PetAge(this.label);

  @override
  final String label;

  @override
  IconData get icon => Icons.cake_outlined;
}

enum PetPersonality implements _ChipOption {
  playful('Juguetón', Icons.toys_outlined),
  calm('Tranquilo', Icons.eco_rounded),
  affectionate('Afectuoso', Icons.favorite_rounded),
  social('Sociable', Icons.sentiment_satisfied_rounded),
  shy('Tímido', Icons.cloud_rounded),
  protective('Protector', Icons.shield_rounded),
  curious('Curioso', Icons.search_rounded),
  independent('Independiente', Icons.pets_rounded),
  loving('Cariñoso', Icons.favorite_rounded),
  goodWithPets('Convivencia con otras mascotas', Icons.pets_rounded),
  goodWithKids('Convivencia con niños', Icons.child_care_rounded);

  const PetPersonality(this.label, this.icon);

  @override
  final String label;

  @override
  final IconData icon;
}

enum PetHealth implements _ChipOption {
  sterilized('Esterilizado', Icons.medical_services_rounded),
  vaccinated('Vacunas al día', Icons.vaccines_outlined),
  dewormed('Desparasitado', Icons.medication_outlined);

  const PetHealth(this.label, this.icon);

  @override
  final String label;

  @override
  final IconData icon;
}

enum PetEnergy implements _ChipOption {
  high('Alta'),
  medium('Media'),
  low('Baja');

  const PetEnergy(this.label);

  @override
  final String label;

  @override
  IconData get icon => Icons.bolt_rounded;
}

class PetFilterSelection {
  const PetFilterSelection({
    this.housing = PetHousing.both,
    this.sex = PetSex.both,
    this.ages = const {},
    this.personalities = const {},
    this.health = const {},
    this.energy,
  });

  final PetHousing housing;
  final PetSex sex;
  final Set<PetAge> ages;
  final Set<PetPersonality> personalities;
  final Set<PetHealth> health;
  final PetEnergy? energy;
}

class PetFiltersScreen extends StatefulWidget {
  const PetFiltersScreen({super.key, required this.initialSelection});

  final PetFilterSelection initialSelection;

  @override
  State<PetFiltersScreen> createState() => _PetFiltersScreenState();
}

class _PetFiltersScreenState extends State<PetFiltersScreen> {
  late PetHousing _housing = widget.initialSelection.housing;
  late PetSex _sex = widget.initialSelection.sex;
  late final Set<PetAge> _ages = {...widget.initialSelection.ages};
  late final Set<PetPersonality> _personalities = {
    ...widget.initialSelection.personalities,
  };
  late final Set<PetHealth> _health = {...widget.initialSelection.health};
  late PetEnergy? _energy = widget.initialSelection.energy;
  // String _species = 'Perro';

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
        personalities: Set.unmodifiable(_personalities),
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
    final background = isDark
        ? theme.scaffoldBackgroundColor
        : AppColors.favoritesBackground;
    final blue = isDark ? scheme.primary : AppColors.favoritesBlue;

    return Scaffold(
      backgroundColor: background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 140,
            child: CustomPaint(
              painter: _HeaderAccent(
                isDark ? const Color(0xFF352C40) : const Color(0xFFFBE5E7),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 0, 8),
                    child: IconButton.filled(
                      tooltip: 'Volver',
                      style: IconButton.styleFrom(
                        minimumSize: const Size.square(48),
                        backgroundColor: scheme.surface,
                        foregroundColor: scheme.onSurface,
                        elevation: 4,
                        shadowColor: Colors.black26,
                      ),
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 36, 20, 24),
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              'Define a la huellita de tus sueños',
                              style: AppTextStyles.greeting.copyWith(
                                fontSize: 36,
                                height: 1.12,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppDimens.space32),
                          // _SegmentedFilter<String>(
                          //   title: '¿Team perro o team gato? 🐶🐱',
                          //   options: const {'Gato': 'Gato', 'Perro': 'Perro'},
                          //   selection: _species,
                          //   color: blue,
                          //   onChanged: (value) => setState(() => _species = value),
                          // ),
                          // const SizedBox(height: AppDimens.space32),
                          _SegmentedFilter(
                            title: '¿En dónde vivirán? 🏡',
                            options: {
                              for (final option in PetHousing.values)
                                option: option.label,
                            },
                            selection: _housing,
                            color: blue,
                            onChanged: (value) =>
                                setState(() => _housing = value),
                          ),
                          const SizedBox(height: AppDimens.space32),
                          _SegmentedFilter(
                            title: '¿Con quién eres compatible? 💘',
                            options: {
                              for (final option in PetSex.values)
                                option: option.label,
                            },
                            selection: _sex,
                            color: blue,
                            onChanged: (value) => setState(() => _sex = value),
                          ),
                          const SizedBox(height: AppDimens.space32),
                          const _FilterHeading('¡Elige tu match perfecto!'),
                          const SizedBox(height: AppDimens.space24),
                          _ChipGroup(
                            title: 'Edad ideal:',
                            color: isDark
                                ? scheme.primary
                                : AppColors.primaryDark,
                            options: PetAge.values,
                            selection: _ages,
                            onSelected: (option, selected) =>
                                _toggle(_ages, option, selected),
                          ),
                          const SizedBox(height: AppDimens.space32),
                          _ChipGroup(
                            title: 'Personalidad:',
                            color: const Color(0xFFFFAE14),
                            options: PetPersonality.values,
                            selection: _personalities,
                            onSelected: (option, selected) =>
                                _toggle(_personalities, option, selected),
                          ),
                          const SizedBox(height: AppDimens.space32),
                          _ChipGroup(
                            title: 'Estado de salud:',
                            color: const Color(0xFF74BC48),
                            options: PetHealth.values,
                            selection: _health,
                            onSelected: (option, selected) =>
                                _toggle(_health, option, selected),
                          ),
                          const SizedBox(height: AppDimens.space32),
                          _ChipGroup(
                            title: 'Nivel de energía:',
                            color: const Color(0xFFFF7900),
                            options: PetEnergy.values,
                            selection: {?_energy},
                            onSelected: (option, selected) => setState(
                              () => _energy = selected ? option : null,
                            ),
                          ),
                          const SizedBox(height: AppDimens.space32),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: blue,
                              foregroundColor: isDark
                                  ? scheme.onPrimary
                                  : Colors.white,
                            ),
                            onPressed: _apply,
                            child: const Text(
                              'Explorar huellitas',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterHeading extends StatelessWidget {
  const _FilterHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _SegmentedFilter<T> extends StatelessWidget {
  const _SegmentedFilter({
    required this.title,
    required this.options,
    required this.selection,
    required this.color,
    required this.onChanged,
  });

  final String title;
  final Map<T, String> options;
  final T selection;
  final Color color;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedForeground = theme.brightness == Brightness.dark
        ? scheme.onPrimary
        : Colors.white;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FilterHeading(title),
        const SizedBox(height: AppDimens.space8),
        LayoutBuilder(
          builder: (context, constraints) {
            final horizontal =
                constraints.maxWidth >=
                MediaQuery.textScalerOf(context).scale(14) * 19;
            return SegmentedButton<T>(
              expandedInsets: horizontal ? EdgeInsets.zero : null,
              direction: horizontal ? Axis.horizontal : Axis.vertical,
              segments: [
                for (final option in options.entries)
                  ButtonSegment(
                    value: option.key,
                    label: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: (constraints.maxWidth - 64).clamp(
                          0.0,
                          double.infinity,
                        ),
                      ),
                      child: Text(option.value, textAlign: TextAlign.center),
                    ),
                  ),
              ],
              selected: {selection},
              selectedIcon: const Icon(Icons.check_rounded, size: 16),
              onSelectionChanged: (values) => onChanged(values.single),
              style: SegmentedButton.styleFrom(
                foregroundColor: scheme.onSurface,
                selectedBackgroundColor: color,
                selectedForegroundColor: selectedForeground,
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                textStyle: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                side: BorderSide(color: scheme.outline),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ChipGroup<T extends _ChipOption> extends StatelessWidget {
  const _ChipGroup({
    required this.title,
    required this.color,
    required this.options,
    required this.selection,
    required this.onSelected,
  });

  final String title;
  final Color color;
  final List<T> options;
  final Set<T> selection;
  final void Function(T, bool) onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : AppColors.darkBackground;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FilterHeading(title),
        const SizedBox(height: AppDimens.space8),
        Wrap(
          spacing: AppDimens.space8,
          runSpacing: AppDimens.space4,
          children: [
            for (final option in options)
              FilterChip(
                label: Text(option.label),
                labelStyle: theme.textTheme.labelLarge?.copyWith(
                  color: selection.contains(option)
                      ? onColor
                      : scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
                avatar: CircleAvatar(
                  backgroundColor: selection.contains(option) ? onColor : color,
                  foregroundColor: selection.contains(option) ? color : onColor,
                  child: Icon(option.icon, size: 16),
                ),
                showCheckmark: false,
                backgroundColor: scheme.surface,
                selectedColor: color,
                selected: selection.contains(option),
                shape: const StadiumBorder(),
                side: BorderSide.none,
                elevation: 2,
                shadowColor: Colors.black26,
                surfaceTintColor: Colors.transparent,
                onSelected: (selected) => onSelected(option, selected),
              ),
          ],
        ),
      ],
    );
  }
}

class _HeaderAccent extends CustomPainter {
  const _HeaderAccent(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width, size.height);
    final shape = Path()
      ..moveTo(0.04, 0)
      ..lineTo(0.97, 0)
      ..cubicTo(1.04, 0.32, 0.98, 0.64, 0.83, 0.56)
      ..cubicTo(0.69, 0.48, 0.69, 0.49, 0.67, 0.78)
      ..cubicTo(0.65, 1.05, 0.51, 0.96, 0.45, 0.54)
      ..cubicTo(0.37, 0, 0.35, 0.18, 0.28, 0.44)
      ..cubicTo(0.18, 0.81, -0.03, 0.66, 0.04, 0)
      ..close();
    canvas.drawPath(shape, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeaderAccent oldDelegate) => color != oldDelegate.color;
}
