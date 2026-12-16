import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/blue_section_header.dart';
import '../../../common/widgets/signed_pet_photo.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/shelter_adoption.dart';
import 'cubit/shelter_adoption_list_cubit.dart';
import 'cubit/shelter_cover_cubit.dart';
import 'shelter_adoption_list.dart';
import 'shelter_page_heading.dart';

class ShelterRequestsScreen extends StatelessWidget {
  const ShelterRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        if (state is! SessionSignedIn ||
            state.access?.allows(AccountPermission.manageShelters) != true) {
          return const SizedBox.shrink();
        }

        final accountId = state.account.id;
        return MultiBlocProvider(
          key: ValueKey(accountId),
          providers: [
            BlocProvider(
              create: (_) => getIt<ShelterAdoptionListCubit>(param1: accountId),
            ),
            BlocProvider(
              create: (_) =>
                  getIt<ShelterCoverCubit>(param1: accountId)..refresh(),
            ),
          ],
          child: _RequestsContent(accountId: accountId),
        );
      },
    );
  }
}

class _RequestsContent extends StatefulWidget {
  const _RequestsContent({required this.accountId});

  final String accountId;

  @override
  State<_RequestsContent> createState() => _RequestsContentState();
}

class _RequestsContentState extends State<_RequestsContent> {
  var _filter = ShelterAdoptionFilter.active;

  Future<void> _refresh() => Future.wait<void>([
    context.read<ShelterAdoptionListCubit>().refresh(_filter),
    context.read<ShelterCoverCubit>().refresh(),
  ]);

  void _openRequest(String id) {
    context.pushNamed(
      AppRoutes.shelterRequestDetailName,
      pathParameters: {AppRoutes.shelterAdoptionId: id},
    );
  }

  void _selectFilter(Set<ShelterAdoptionFilter> selection) {
    setState(() => _filter = selection.single);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = theme.brightness == Brightness.light
        ? AppColors.favoritesBackground
        : theme.scaffoldBackgroundColor;
    return ColoredBox(
      color: background,
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          key: const PageStorageKey('shelterRequests'),
          padding: EdgeInsets.zero,
          children: [
            BlueSectionHeader(
              contentBackground: background,
              child: ShelterPageHeading(
                title: 'Solicitudes de adopción',
                style: AppTextStyles.greeting.copyWith(
                  fontSize: 32,
                  color: Colors.white,
                ),
                actions: [
                  _ShelterCoverAvatar(accountId: widget.accountId),
                  IconButton.filledTonal(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white10,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.square(44),
                    ),
                    tooltip: 'Perfil',
                    onPressed: () => Scaffold.of(context).openEndDrawer(),
                    icon: const Icon(Icons.person_rounded),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.space16,
                    ),
                    child: SegmentedButton<ShelterAdoptionFilter>(
                      expandedInsets: EdgeInsets.zero,
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: ShelterAdoptionFilter.active,
                          label: Text('Todos', textAlign: TextAlign.center),
                        ),
                        ButtonSegment(
                          value: ShelterAdoptionFilter.inProgress,
                          label: Text(
                            'En proceso',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                      selected: {_filter},
                      onSelectionChanged: _selectFilter,
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              bottom: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: ShelterAdoptionList(
                    filter: _filter,
                    routePath: AppRoutes.shelterRequests,
                    onSelected: _openRequest,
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

class _ShelterCoverAvatar extends StatelessWidget {
  const _ShelterCoverAvatar({required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context) {
    final cover = context.watch<ShelterCoverCubit>().state;
    return ClipOval(
      child: SizedBox.square(
        dimension: 44,
        child: SignedPetPhoto(
          accountId: accountId,
          url: cover?.url,
          expiresAt: cover?.expiresAt,
          semanticLabel: 'Foto del refugio',
        ),
      ),
    );
  }
}
