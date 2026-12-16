import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../../pets/presentation/preview_card.dart';
import '../domain/admin_shelter_request.dart';
import 'admin_shelter_labels.dart';
import 'admin_shelter_photo_banner.dart';
import 'cubit/admin_shelter_detail_cubit.dart';

class AdminRequestDetailScreen extends StatelessWidget {
  const AdminRequestDetailScreen({required this.requestId, super.key});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        if (state is! SessionSignedIn ||
            state.signingOut ||
            state.access?.allows(AccountPermission.admin) != true) {
          return const SizedBox.shrink();
        }

        return BlocProvider(
          key: ValueKey((state.account.id, requestId)),
          create: (_) =>
              getIt<AdminShelterDetailCubit>(param1: requestId)..refresh(),
          child: _AdminRequestDetailContent(accountId: state.account.id),
        );
      },
    );
  }
}

class _AdminRequestDetailContent extends StatefulWidget {
  const _AdminRequestDetailContent({required this.accountId});

  final String accountId;

  @override
  State<_AdminRequestDetailContent> createState() =>
      _AdminRequestDetailContentState();
}

class _AdminRequestDetailContentState
    extends State<_AdminRequestDetailContent> {
  bool? _wasCurrent;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.isCurrentOf(context);
    if (current == true && _wasCurrent == false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          context.read<AdminShelterDetailCubit>().refresh();
        }
      });
    }
    _wasCurrent = current;
  }

  void _openIdentityReview(String requestId) {
    context.pushNamed(
      AppRoutes.adminIdentityReviewName,
      pathParameters: {AppRoutes.adminRequestId: requestId},
    );
  }

  void _onApproval(BuildContext context, AdminShelterDetailState state) {
    if (state case AdminShelterDetailLoaded(
      approval: AdminShelterApproval.saved,
    )) {
      final messenger = ScaffoldMessenger.of(context);
      context.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Solicitud aprobada.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminShelterDetailCubit, AdminShelterDetailState>(
      listener: _onApproval,
      builder: (context, state) {
        final saving =
            state is AdminShelterDetailLoaded &&
            state.approval == AdminShelterApproval.saving;
        final cubit = context.read<AdminShelterDetailCubit>();
        return PopScope(
          canPop: !saving,
          child: Scaffold(
            appBar: AppBar(title: const Text('Solicitud')),
            body: SafeArea(
              top: false,
              child: RefreshIndicator(
                onRefresh: cubit.refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppDimens.space16),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: switch (state) {
                          AdminShelterDetailLoading() => const Center(
                            child: CircularProgressIndicator(
                              semanticsLabel: 'Cargando solicitud',
                            ),
                          ),
                          AdminShelterDetailNotFound() => const Text(
                            'Esta solicitud ya no está disponible.',
                          ),
                          AdminShelterDetailFailed() => Column(
                            spacing: AppDimens.space8,
                            children: [
                              const Text('No pudimos cargar la solicitud.'),
                              FilledButton(
                                onPressed: cubit.refresh,
                                child: const Text('Reintentar'),
                              ),
                            ],
                          ),
                          AdminShelterDetailLoaded() => _ShelterDetails(
                            accountId: widget.accountId,
                            state: state,
                            onApprove: cubit.approve,
                            onRetryPhotos: cubit.retryPhotos,
                            onReviewIdentity: () =>
                                _openIdentityReview(state.shelter.request.id),
                          ),
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ShelterDetails extends StatelessWidget {
  const _ShelterDetails({
    required this.accountId,
    required this.onRetryPhotos,
    required this.state,
    required this.onApprove,
    required this.onReviewIdentity,
  });

  final String accountId;
  final VoidCallback onRetryPhotos;
  final AdminShelterDetailLoaded state;
  final VoidCallback onApprove;
  final VoidCallback onReviewIdentity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shelter = state.shelter;
    final verification = shelter.verificationStatus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimens.space16,
      children: [
        AdminShelterPhotoBanner(
          accountId: accountId,
          shelterName: shelter.request.name,
          photos: state.photos,
          loadFailed: state.photoLoadFailed,
          onRetry: state.approval == AdminShelterApproval.saving
              ? null
              : onRetryPhotos,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimens.space4,
          children: [
            Semantics(
              header: true,
              child: Text(
                shelter.request.name,
                style: theme.textTheme.headlineLarge,
              ),
            ),
            Text(
              'Estado: ${shelter.request.status.label}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        PreviewCardSurface(
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppDimens.space16,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Datos del refugio',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                _DetailField(
                  label: 'Correo',
                  value: shelter.contactEmail ?? 'Sin correo',
                ),
                _DetailField(label: 'Teléfono', value: shelter.phone),
                _DetailField(
                  label: 'Dirección',
                  value: '${shelter.address}, ${shelter.request.city}',
                ),
                if (shelter.reviewedAt case final date?)
                  _DetailField(
                    label: 'Fecha de revisión',
                    value: MaterialLocalizations.of(context)
                        .formatMediumDate(date.toLocal()),
                  ),
                if (shelter.rejectionReason case final reason?)
                  _DetailField(label: 'Motivo del rechazo', value: reason),
              ],
            ),
          ),
        ),
        _IdentityStatusTile(
          verification: shelter.verification,
          onReview: shelter.canReviewIdentity ? onReviewIdentity : null,
        ),
        if (state.approval == AdminShelterApproval.conflict)
          const Text(
            'Actualizamos la solicitud. Revisa su estado antes de continuar.',
          ),
        if (state.approval == AdminShelterApproval.failed)
          const Text('No pudimos aprobar la solicitud. Inténtalo de nuevo.'),
        if (shelter.request.status == AdminShelterStatus.pending) ...[
          if (verification != RepresentativeVerificationStatus.approved)
            const Text('El representante necesita una verificación aprobada.'),
          if (verification == RepresentativeVerificationStatus.approved &&
              state.photos != null &&
              !state.hasAvailablePhoto)
            const Text(
              'Se necesita una foto del refugio para aprobar la solicitud.',
            ),
          if (state.approval == AdminShelterApproval.saving)
            const LinearProgressIndicator(
              semanticsLabel: 'Aprobando solicitud',
            ),
          FilledButton(
            onPressed: state.canApprove ? onApprove : null,
            child: const Text('Aprobar'),
          ),
        ],
      ],
    );
  }
}

class _IdentityStatusTile extends StatelessWidget {
  const _IdentityStatusTile({
    required this.verification,
    required this.onReview,
  });

  final RepresentativeVerification? verification;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = verification?.status;
    final reason = verification?.rejectionReason;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: onReview == null
          ? theme.colorScheme.surfaceContainerLow
          : theme.colorScheme.secondaryContainer,
      child: ListTile(
        onTap: onReview,
        leading: Icon(switch (status) {
          RepresentativeVerificationStatus.approved => Icons.verified_outlined,
          RepresentativeVerificationStatus.rejected => Icons.error_outline,
          _ => Icons.badge_outlined,
        }),
        title: const Text('Verificación del representante'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(status?.label ?? 'Sin verificación disponible'),
            if (reason != null) Text(reason),
          ],
        ),
        trailing: onReview == null ? null : const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.space4,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(value, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
