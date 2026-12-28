import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../domain/shelter_adoption.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import 'cubit/shelter_adoption_list_cubit.dart';
import 'shelter_adoption_status_label.dart';
import 'shelter_adoption_tile.dart';

class ShelterAdoptionList extends StatefulWidget {
  const ShelterAdoptionList({
    super.key,
    required this.filter,
    required this.routePath,
    required this.onSelected,
  });

  final ShelterAdoptionFilter filter;
  final String routePath;
  final ValueChanged<String> onSelected;

  @override
  State<ShelterAdoptionList> createState() => _ShelterAdoptionListState();
}

class _ShelterAdoptionListState extends State<ShelterAdoptionList> {
  GoRouter? _router;
  bool _wasVisible = false;

  bool get _isVisible {
    final router = _router;
    return router != null &&
        router.routerDelegate.currentConfiguration.isNotEmpty &&
        router.state.uri.path == widget.routePath;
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
  void didUpdateWidget(ShelterAdoptionList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filter != oldWidget.filter && _isVisible) {
      _refreshAfterFrame();
    }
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
    if (becameVisible) _refreshAfterFrame();
  }

  void _refreshAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isVisible) unawaited(_refresh());
    });
  }

  Future<void> _refresh() =>
      context.read<ShelterAdoptionListCubit>().refresh(widget.filter);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShelterAdoptionListCubit, ShelterAdoptionListState>(
      builder: (context, state) {
        final status = state.filter == widget.filter
            ? state.status
            : ShelterAdoptionListStatus.loading;
        return Padding(
          padding: const EdgeInsets.all(AppDimens.space16),
          child: switch (status) {
            ShelterAdoptionListStatus.loading => const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Cargando solicitudes',
              ),
            ),
            ShelterAdoptionListStatus.unavailable => _ListMessage(
              message: 'No tienes un refugio con el registro completo.',
              onRetry: _refresh,
            ),
            ShelterAdoptionListStatus.failed => _ListMessage(
              message: 'No pudimos cargar las solicitudes.',
              onRetry: _refresh,
            ),
            ShelterAdoptionListStatus.loaded => _buildRows(state),
          },
        );
      },
    );
  }

  Widget _buildRows(ShelterAdoptionListState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.refreshFailed)
          _ListMessage(
            message: 'No pudimos actualizar las solicitudes.',
            onRetry: _refresh,
          ),
        if (state.adoptions.isEmpty)
          _ListMessage(
            message: switch (widget.filter) {
              ShelterAdoptionFilter.active => 'No hay solicitudes activas.',
              ShelterAdoptionFilter.inProgress =>
                'No hay adopciones en proceso.',
            },
          ),
        for (final adoption in state.adoptions)
          ShelterAdoptionTile(
            key: ValueKey(adoption.id),
            accountId: switch (context.read<SessionCubit>().state) {
              SessionSignedIn(:final account) => account.id,
              _ => null,
            },
            coverPhotoUrl: adoption.coverPhotoUrl,
            coverPhotoExpiresAt: adoption.coverPhotoExpiresAt,
            petName: adoption.petName.isEmpty
                ? 'Perro no disponible'
                : adoption.petName,
            applicantName: adoption.applicantName.isEmpty
                ? 'Sin nombre'
                : adoption.applicantName,
            status: adoption.status.label,
            onTap: () => widget.onSelected(adoption.id),
          ),
      ],
    );
  }
}

class _ListMessage extends StatelessWidget {
  const _ListMessage({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.space24),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: AppDimens.space16),
            FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ],
      ),
    );
  }
}
