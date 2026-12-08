import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/blue_section_header.dart';
import '../../../config/routing/router.dart';
import '../../pets/presentation/bimba_preview.dart';
import '../../pets/presentation/preview_card.dart';
import '../../pets/presentation/preview_pet_grid.dart';
import 'shelter_adoption_session.dart';

class ShelterRequestsScreen extends StatefulWidget {
  const ShelterRequestsScreen({super.key});

  @override
  State<ShelterRequestsScreen> createState() => _ShelterRequestsScreenState();
}

class _ShelterRequestsScreenState extends State<ShelterRequestsScreen> {
  _ShelterFilterValue _filter = _ShelterFilterValue.all;

  @override
  Widget build(BuildContext context) {
    final session = ShelterAdoptionScope.of(context);
    final theme = Theme.of(context);
    final background = theme.brightness == Brightness.light
        ? AppColors.favoritesBackground
        : theme.scaffoldBackgroundColor;
    final requests = _AdoptionList(
      key: const PageStorageKey('shelterRequests'),
      adoptions: session.pending,
      emptyMessage: 'No hay solicitudes pendientes.',
      detailRouteName: AppRoutes.shelterRequestDetailName,
    );
    return ColoredBox(
      color: background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BlueSectionHeader(
            contentBackground: background,
            child: _ShelterHeading(
              title: 'Solicitudes de adopción',
              style: AppTextStyles.greeting.copyWith(fontSize: 32, color: Colors.white),
              profileStyle: IconButton.styleFrom(
                backgroundColor: Colors.white10,
                foregroundColor: Colors.white,
                minimumSize: const Size.square(44),
              ),
            ),
          ),
          SafeArea(
            top: false,
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: _ShelterFilter(
                  value: _filter,
                  onChanged: (value) => setState(() => _filter = value),
                ),
              ),
            ),
          ),
          Expanded(child: SafeArea(top: false, bottom: false, child: requests)),
        ],
      ),
    );
  }
}

enum _ShelterFilterValue { all, inProgress }

class ShelterDogsScreen extends StatefulWidget {
  const ShelterDogsScreen({this.initiallyInProgress = false, super.key});

  final bool initiallyInProgress;

  @override
  State<ShelterDogsScreen> createState() => _ShelterDogsScreenState();
}

class _ShelterDogsScreenState extends State<ShelterDogsScreen> {
  late _ShelterFilterValue _tab = widget.initiallyInProgress
      ? _ShelterFilterValue.inProgress
      : _ShelterFilterValue.all;

  @override
  Widget build(BuildContext context) {
    final session = ShelterAdoptionScope.of(context);
    final dogs = session.dogs;

    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                child: _ShelterHeading(
                  title: 'Perros del refugio',
                  onAddDog: () =>
                      context.pushNamed(AppRoutes.shelterAddDogName),
                  style: AppTextStyles.greeting.copyWith(
                    fontSize: 36,
                    height: 1.13,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              _ShelterFilter(
                value: _tab,
                onChanged: (value) => setState(() => _tab = value),
              ),
              Expanded(
                child: switch (_tab) {
                  _ShelterFilterValue.all => SingleChildScrollView(
                    key: const PageStorageKey('shelterInventory'),
                    padding: const EdgeInsets.all(AppDimens.space16),
                    child: dogs.isEmpty
                        ? const _ShelterEmptyState('No hay perros en el refugio.')
                        : PreviewPetGrid(
                            pets: dogs,
                            buildCard: (dog, imageHeight) => PreviewCardSurface(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Image.asset(
                                    dog.imageAsset,
                                    height: imageHeight,
                                    fit: BoxFit.cover,
                                    alignment: const Alignment(0, -0.5),
                                    excludeFromSemantics: true,
                                  ),
                                  PreviewCardCaption(title: dog.name, subtitle: dog.age),
                                ],
                              ),
                            ),
                          ),
                  ),
                  _ShelterFilterValue.inProgress => _AdoptionList(
                    key: const PageStorageKey('shelterInProgress'),
                    adoptions: session.inProgress,
                    emptyMessage: 'No hay adopciones en proceso.',
                    detailRouteName: AppRoutes.shelterInProgressDetailName,
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShelterFilter extends StatelessWidget {
  const _ShelterFilter({required this.value, required this.onChanged});

  final _ShelterFilterValue value;
  final ValueChanged<_ShelterFilterValue> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppDimens.space16),
    child: SegmentedButton<_ShelterFilterValue>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(
          value: _ShelterFilterValue.all,
          label: Text('Todos', textAlign: TextAlign.center),
        ),
        ButtonSegment(
          value: _ShelterFilterValue.inProgress,
          label: Text('En proceso', textAlign: TextAlign.center),
        ),
      ],
      selected: {value},
      onSelectionChanged: (selection) => onChanged(selection.single),
    ),
  );
}

class _ShelterHeading extends StatelessWidget {
  const _ShelterHeading({
    required this.title,
    required this.style,
    this.onAddDog,
    this.profileStyle,
  });

  final String title;
  final TextStyle style;
  final VoidCallback? onAddDog;
  final ButtonStyle? profileStyle;

  @override
  Widget build(BuildContext context) {
    final heading = Semantics(header: true, child: Text(title, style: style));
    final actions = [
      if (onAddDog != null)
        IconButton.filled(
          tooltip: 'Agregar perro',
          onPressed: onAddDog,
          icon: const Icon(Icons.add_rounded),
        ),
      IconButton.filledTonal(
        style: profileStyle,
        tooltip: 'Perfil',
        onPressed: () => Scaffold.of(context).openEndDrawer(),
        icon: const Icon(Icons.person_rounded),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final scaledSize = MediaQuery.textScalerOf(context)
            .scale(style.fontSize!);
        if (constraints.maxWidth < 320 && scaledSize > 40) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: AppDimens.space8,
                children: actions,
              ),
              heading,
            ],
          );
        }

        return Row(
          spacing: AppDimens.space8,
          children: [
            Expanded(child: heading),
            ...actions,
          ],
        );
      },
    );
  }
}

class _AdoptionList extends StatelessWidget {
  const _AdoptionList({required this.adoptions, required this.emptyMessage, required this.detailRouteName, super.key});

  final Iterable<ShelterAdoption> adoptions;
  final String emptyMessage;
  final String detailRouteName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    void openRequest(ShelterAdoption adoption) =>
        context.pushNamed(detailRouteName, pathParameters: {AppRoutes.shelterAdoptionId: adoption.id});

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: ListView(
          padding: const EdgeInsets.all(AppDimens.space16),
          children: [
            if (adoptions.isEmpty) _ShelterEmptyState(emptyMessage),
            for (final adoption in adoptions)
              Padding(
                key: ValueKey(adoption.dog.name),
                padding: const EdgeInsets.only(bottom: AppDimens.space16),
                child: PreviewCardSurface(
                  child: Semantics(
                    button: true,
                    label: 'Ver solicitud de ${adoption.dog.name}',
                    value: 'Solicitante: ${adoption.applicant}',
                    excludeSemantics: true,
                    onTap: () => openRequest(adoption),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.space8,
                        vertical: AppDimens.space4,
                      ),
                      horizontalTitleGap: AppDimens.space8,
                      minVerticalPadding: AppDimens.space4,
                      titleTextStyle: theme.textTheme.headlineMedium,
                      subtitleTextStyle: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      title: Text(adoption.dog.name),
                      subtitle: Text('Solicitante: ${adoption.applicant}'),
                      leading: const CircleAvatar(
                        radius: 26,
                        foregroundImage: AssetImage(BimbaPreview.imageAsset),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => openRequest(adoption),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ShelterEmptyState extends StatelessWidget {
  const _ShelterEmptyState(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppDimens.space24),
    child: Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
  );
}
