import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/shelter_adoption.dart';
import '../domain/shelter_inventory.dart';
import 'cubit/shelter_adoption_list_cubit.dart';
import 'cubit/shelter_inventory_cubit.dart';
import 'shelter_adoption_list.dart';
import 'shelter_dog_detail_screen.dart';
import 'shelter_inventory_view.dart';
import 'shelter_page_heading.dart';

class ShelterDogsPage extends StatelessWidget {
  const ShelterDogsPage({super.key});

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
              create: (_) => getIt<ShelterInventoryCubit>(param1: accountId),
            ),
            BlocProvider(
              create: (_) => getIt<ShelterAdoptionListCubit>(param1: accountId),
            ),
          ],
          child: ShelterDogsScreen(accountId: accountId),
        );
      },
    );
  }
}

class ShelterDogsScreen extends StatefulWidget {
  const ShelterDogsScreen({super.key, required this.accountId});

  final String accountId;

  @override
  State<ShelterDogsScreen> createState() => _ShelterDogsScreenState();
}

enum _DogsTab { all, inProgress }

class _ShelterDogsScreenState extends State<ShelterDogsScreen> {
  // A fresh detail deep link should return to the list that opened it.
  late _DogsTab _tab =
      GoRouterState.of(context).topRoute?.name ==
          AppRoutes.shelterInProgressDetailName
      ? _DogsTab.inProgress
      : _DogsTab.all;

  GoRouter? _router;
  bool _wasInventoryVisible = false;

  bool get _isInventoryVisible {
    final router = _router;
    return _tab == _DogsTab.all &&
        router != null &&
        router.routerDelegate.currentConfiguration.isNotEmpty &&
        router.state.uri.path == AppRoutes.shelterDogs;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.of(context);
    if (!identical(_router, router)) {
      _router?.routerDelegate.removeListener(_onVisibilityChanged);
      _router = router;
      router.routerDelegate.addListener(_onVisibilityChanged);
    }
    _onVisibilityChanged();
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_onVisibilityChanged);
    super.dispose();
  }

  void _onVisibilityChanged() {
    final router = _router;
    if (_tab != _DogsTab.all &&
        router != null &&
        router.routerDelegate.currentConfiguration.isNotEmpty &&
        router.state.topRoute?.name == AppRoutes.shelterDogDetailName) {
      setState(() => _tab = _DogsTab.all);
    }
    final visible = _isInventoryVisible;
    final becameVisible = visible && !_wasInventoryVisible;
    _wasInventoryVisible = visible;
    if (!becameVisible) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isInventoryVisible) {
        unawaited(_refreshInventory(queueIfBusy: true));
      }
    });
  }

  void _openPet(ShelterInventoryPet pet, ShelterInventory inventory) {
    context.pushNamed(
      AppRoutes.shelterDogDetailName,
      pathParameters: {AppRoutes.shelterPetId: pet.id},
      extra: ShelterDogDetailPreview(
        accountId: widget.accountId,
        pet: pet,
        shelterName: inventory.shelterName,
        shelterIdentityVerified: inventory.identityVerified,
      ),
    );
  }

  void _openAdoption(String id) {
    context.pushNamed(
      AppRoutes.shelterInProgressDetailName,
      pathParameters: {AppRoutes.shelterAdoptionId: id},
    );
  }

  Future<void> _refreshAdoptions() => context
      .read<ShelterAdoptionListCubit>()
      .refresh(ShelterAdoptionFilter.inProgress);

  void _selectTab(Set<_DogsTab> selection) {
    setState(() => _tab = selection.single);
    _onVisibilityChanged();
  }

  Future<void> _refreshInventory({bool queueIfBusy = false}) async {
    if (!_isInventoryVisible) return;
    final session = context.read<SessionCubit>();
    await session.refreshAccess();
    final current = session.state;
    if (!mounted ||
        !_isInventoryVisible ||
        current is! SessionSignedIn ||
        current.access?.allows(AccountPermission.manageShelters) != true) {
      return;
    }
    await context.read<ShelterInventoryCubit>().refresh(
      queueIfBusy: queueIfBusy,
    );
  }

  void _showRefreshFailure(BuildContext context, ShelterInventoryState state) {
    if (!_isInventoryVisible) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No pudimos actualizar la lista de perros.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    child: Scaffold(
      body: BlocListener<ShelterInventoryCubit, ShelterInventoryState>(
        listenWhen: (_, state) =>
            state is ShelterInventoryLoaded &&
            state.refreshStatus == ShelterInventoryRefreshStatus.failed,
        listener: _showRefreshFailure,
        child: _buildContent(context),
      ),
    ),
  );

  Widget _buildContent(BuildContext context) {
    final inventoryTab = _tab == _DogsTab.all;
    final header = Column(
      children: [
        Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              child: ShelterPageHeading(
                title: 'Perros del refugio',
                style: AppTextStyles.greeting.copyWith(
                  fontSize: 36,
                  height: 1.13,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                actions: [
                  IconButton.filled(
                    tooltip: 'Agregar perro',
                    onPressed: () =>
                        context.pushNamed(AppRoutes.shelterAddDogName),
                    icon: const Icon(Icons.add_rounded),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Perfil',
                    onPressed: () => Scaffold.of(context).openEndDrawer(),
                    icon: const Icon(Icons.person_rounded),
                  ),
                ],
              ),
            ),
            if (inventoryTab)
              PositionedDirectional(
                top: AppDimens.space4,
                end: AppDimens.space16,
                child:
                    BlocSelector<
                      ShelterInventoryCubit,
                      ShelterInventoryState,
                      bool
                    >(
                      selector: (state) =>
                          state is ShelterInventoryLoaded &&
                          state.refreshStatus ==
                              ShelterInventoryRefreshStatus.refreshing,
                      builder: (context, refreshing) => refreshing
                          ? const SizedBox.square(
                              dimension: AppDimens.space16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                semanticsLabel: 'Actualizando perros',
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.space16),
          child: SegmentedButton<_DogsTab>(
            expandedInsets: EdgeInsets.zero,
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: _DogsTab.all,
                label: Text('Todos', textAlign: TextAlign.center),
              ),
              ButtonSegment(
                value: _DogsTab.inProgress,
                label: Text('En proceso', textAlign: TextAlign.center),
              ),
            ],
            selected: {_tab},
            onSelectionChanged: _selectTab,
          ),
        ),
      ],
    );

    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scrollHeader =
                  constraints.maxHeight < 300 ||
                  constraints.maxWidth < 280 ||
                  MediaQuery.textScalerOf(context).scale(36) > 54;
              final scrollView = CustomScrollView(
                key: PageStorageKey(
                  inventoryTab ? 'shelterInventory' : 'shelterInProgress',
                ),
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (scrollHeader) SliverToBoxAdapter(child: header),
                  if (inventoryTab)
                    ShelterInventoryView(
                      accountId: widget.accountId,
                      onRefresh: _refreshInventory,
                      onPetSelected: _openPet,
                    )
                  else
                    SliverToBoxAdapter(
                      child: ShelterAdoptionList(
                        filter: ShelterAdoptionFilter.inProgress,
                        routePath: AppRoutes.shelterDogs,
                        onSelected: _openAdoption,
                      ),
                    ),
                ],
              );
              final content = RefreshIndicator(
                onRefresh: inventoryTab ? _refreshInventory : _refreshAdoptions,
                child: scrollView,
              );
              return scrollHeader
                  ? content
                  : Column(
                      children: [
                        header,
                        Expanded(child: content),
                      ],
                    );
            },
          ),
        ),
      ),
    );
  }
}
