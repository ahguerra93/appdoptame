import 'package:flutter/material.dart';

import '../../../common/app_dimens.dart';
import '../../../common/domain/adoption_status.dart';
import '../../../common/widgets/signed_pet_photo.dart';
import '../domain/adopter_adoption_request.dart';
import 'cubit/adopter_adoptions_cubit.dart';
import 'favorites_tab_feedback.dart';
import 'preview_card.dart';

class AdopterAdoptionsContent extends StatelessWidget {
  const AdopterAdoptionsContent({
    required this.state,
    required this.accountId,
    required this.onRetry,
    required this.onLoadMore,
    super.key,
  });

  final String accountId;
  final AdopterAdoptionsState state;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) => switch (state) {
    AdopterAdoptionsLoading() => const FavoritesTabLoading(
      'Cargando solicitudes de adopción',
    ),
    AdopterAdoptionsFailed() => FavoritesTabMessage(
      'No pudimos cargar tus solicitudes de adopción.',
      onRetry: onRetry,
    ),
    final AdopterAdoptionsLoaded loaded => _buildRequests(loaded),
  };

  Widget _buildRequests(AdopterAdoptionsLoaded state) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppDimens.space16,
    children: [
      if (state.status == AdopterAdoptionLoadStatus.refreshing)
        const LinearProgressIndicator(
          semanticsLabel: 'Actualizando solicitudes de adopción',
        ),
      for (final request in state.entries)
        _AdoptionRequestCard(
          key: ValueKey(request.id),
          request: request,
          accountId: accountId,
        ),
      if (state.entries.isEmpty &&
          state.status == AdopterAdoptionLoadStatus.idle)
        const FavoritesTabMessage('No tienes adopciones en proceso.'),
      ?_buildFooter(state),
    ],
  );

  Widget? _buildFooter(AdopterAdoptionsLoaded state) => switch (state.status) {
    AdopterAdoptionLoadStatus.refreshFailed => FavoritesTabMessage(
      'No pudimos actualizar tus solicitudes de adopción.',
      onRetry: onRetry,
    ),
    AdopterAdoptionLoadStatus.pageFailed => FavoritesTabMessage(
      'No pudimos cargar más solicitudes de adopción.',
      onRetry: onLoadMore,
    ),
    AdopterAdoptionLoadStatus.loadingMore => const FavoritesTabLoading(
      'Cargando más solicitudes de adopción',
    ),
    AdopterAdoptionLoadStatus.idle when state.hasMore => Center(
      child: OutlinedButton(
        onPressed: onLoadMore,
        child: const Text('Cargar más'),
      ),
    ),
    _ => null,
  };
}

class _AdoptionRequestCard extends StatelessWidget {
  const _AdoptionRequestCard({
    required this.request,
    required this.accountId,
    super.key,
  });

  final AdopterAdoptionRequest request;
  final String accountId;

  String get _statusLabel => switch (request.status) {
    AdoptionStatus.awaitingVerification =>
      'Verificación de identidad pendiente',
    AdoptionStatus.pending => 'En espera de la decisión del refugio',
    AdoptionStatus.inProgress => 'Periodo de prueba',
    AdoptionStatus.completed => 'Adopción completada',
    AdoptionStatus.rejected => 'Solicitud rechazada',
    AdoptionStatus.cancelled => 'Periodo de prueba cancelado',
    AdoptionStatus.closedUnavailable => 'Mascota no disponible',
  };

  String _formatDate(DateTime value) {
    final date = value.toLocal();
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final petName = request.petName;
    final inTrial = request.status == AdoptionStatus.inProgress;
    return PreviewCardSurface(
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppDimens.space16),
        titleAlignment: ListTileTitleAlignment.top,
        leading: ClipOval(
          child: SizedBox.square(
            dimension: 48,
            child: SignedPetPhoto(
              accountId: accountId,
              url: request.coverPhotoUrl,
              expiresAt: request.coverPhotoExpiresAt,
              semanticLabel: petName,
            ),
          ),
        ),
        titleTextStyle: theme.textTheme.headlineMedium,
        subtitleTextStyle: theme.textTheme.bodyLarge,
        title: Text(
          petName == null || petName.isEmpty
              ? 'Mascota no disponible'
              : petName,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimens.space4,
          children: [
            Text(_statusLabel, style: theme.textTheme.titleSmall),
            Text('Solicitud del ${_formatDate(request.createdAt)}'),
            if (request.approvedAt case final DateTime approvedAt when inTrial)
              Text('Aprobada el ${_formatDate(approvedAt)}'),
            if (request.reviewDueAt case final DateTime reviewDueAt
                when inTrial)
              Text('Fecha límite de revisión: ${_formatDate(reviewDueAt)}'),
          ],
        ),
      ),
    );
  }
}
