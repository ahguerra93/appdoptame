import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/shelter_name.dart';
import '../../../common/widgets/blue_section_header.dart';
import '../../../common/widgets/signed_pet_photo.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../../pets/presentation/preview_card.dart';
import '../domain/admin_shelter_request.dart';
import 'admin_shelter_labels.dart';
import 'cubit/admin_shelter_list_cubit.dart';

class AdminRequestsScreen extends StatelessWidget {
  const AdminRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        if (state is! SessionSignedIn ||
            state.access?.allows(AccountPermission.admin) != true) {
          return const SizedBox.shrink();
        }

        return BlocProvider(
          key: ValueKey(state.account.id),
          create: (_) => getIt<AdminShelterListCubit>(),
          child: _AdminRequestsContent(accountId: state.account.id),
        );
      },
    );
  }
}

class _AdminRequestsContent extends StatefulWidget {
  const _AdminRequestsContent({required this.accountId});

  final String accountId;

  @override
  State<_AdminRequestsContent> createState() => _AdminRequestsContentState();
}

class _AdminRequestsContentState extends State<_AdminRequestsContent> {
  GoRouter? _router;
  bool _wasVisible = false;

  bool get _isVisible {
    final router = _router;
    return router != null &&
        router.routerDelegate.currentConfiguration.isNotEmpty &&
        router.state.uri.path == AppRoutes.adminShelters;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.of(context);
    if (!identical(router, _router)) {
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
    final visible = _isVisible;
    final becameVisible = visible && !_wasVisible;
    _wasVisible = visible;
    if (becameVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isVisible) unawaited(_refresh());
      });
    }
  }

  Future<void> _refresh() => context.read<AdminShelterListCubit>().refresh();

  void _selectPeriod(Set<AdminShelterRequestPeriod> selection) {
    unawaited(context.read<AdminShelterListCubit>().select(selection.single));
  }

  void _openRequest(String shelterId) {
    context.pushNamed(
      AppRoutes.adminShelterDetailName,
      pathParameters: {AppRoutes.adminRequestId: shelterId},
    );
  }

  List<Widget> _buildRequests(AdminShelterListState state) => switch (state) {
    AdminShelterListLoading() => [
      const Center(
        child: CircularProgressIndicator(
          semanticsLabel: 'Cargando solicitudes',
        ),
      ),
    ],
    AdminShelterListFailed() => [
      _ListMessage('No pudimos cargar las verificaciones.', onRetry: _refresh),
    ],
    AdminShelterListLoaded(:final requests, :final refreshFailed) => [
      if (refreshFailed)
        _ListMessage(
          'No pudimos actualizar las verificaciones.',
          onRetry: _refresh,
        ),
      if (requests.isEmpty)
        _ListMessage(switch (state.period) {
          AdminShelterRequestPeriod.current =>
            'No hay identidades por verificar.',
          AdminShelterRequestPeriod.past => 'No hay verificaciones pasadas.',
        }),
      for (final request in requests)
        _RequestTile(
          key: ValueKey(request.id),
          accountId: widget.accountId,
          request: request,
          onTap: () => _openRequest(request.id),
        ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminShelterListCubit>().state;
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
          key: const PageStorageKey('adminShelterRequests'),
          padding: EdgeInsets.zero,
          children: [
            BlueSectionHeader(
              contentBackground: background,
              child: Row(
                spacing: AppDimens.space8,
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Administración',
                        style: AppTextStyles.greeting.copyWith(
                          fontSize: 32,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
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
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.space16,
                      0,
                      AppDimens.space16,
                      AppDimens.space16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppDimens.space16,
                      children: [
                        SegmentedButton<AdminShelterRequestPeriod>(
                          expandedInsets: EdgeInsets.zero,
                          showSelectedIcon: false,
                          style: SegmentedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimens.space4,
                              vertical: AppDimens.space8,
                            ),
                          ),
                          segments: const [
                            ButtonSegment(
                              value: AdminShelterRequestPeriod.current,
                              label: Text(
                                'Por verificar',
                                textAlign: TextAlign.center,
                              ),
                            ),
                            ButtonSegment(
                              value: AdminShelterRequestPeriod.past,
                              label: Text(
                                'Verificaciones pasadas',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                          selected: {state.period},
                          onSelectionChanged: _selectPeriod,
                        ),
                        ..._buildRequests(state),
                      ],
                    ),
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

class _RequestTile extends StatelessWidget {
  const _RequestTile({
    required this.accountId,
    required this.request,
    required this.onTap,
    super.key,
  });

  final String accountId;

  final AdminShelterRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return PreviewCardSurface(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.space8,
          vertical: AppDimens.space4,
        ),
        horizontalTitleGap: AppDimens.space8,
        titleTextStyle: theme.textTheme.headlineMedium,
        title: ShelterName(request.name, verified: request.identityVerified),
        subtitle: Text.rich(
          TextSpan(
            text: '${request.city} · ',
            children: [
              TextSpan(
                text: request.identityStatus?.label ?? 'Sin verificación',
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        leading: ClipOval(
          child: SizedBox.square(
            dimension: 52,
            child: SignedPetPhoto(
              accountId: accountId,
              url: request.cover?.url,
              expiresAt: request.cover?.expiresAt,
              placeholder: const CircleAvatar(
                radius: 26,
                child: Icon(Icons.home_work_outlined),
              ),
            ),
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

class _ListMessage extends StatelessWidget {
  const _ListMessage(this.message, {this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppDimens.space8,
      children: [
        Text(message, textAlign: TextAlign.center),
        if (onRetry != null)
          FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
      ],
    );
  }
}
