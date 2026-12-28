import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../common/widgets/shelter_name.dart';
import '../../../common/widgets/identity_review_tile.dart';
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

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminShelterDetailCubit>().state;
    final cubit = context.read<AdminShelterDetailCubit>();
    return Scaffold(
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
    );
  }
}

class _ShelterDetails extends StatelessWidget {
  const _ShelterDetails({
    required this.accountId,
    required this.onRetryPhotos,
    required this.state,
    required this.onReviewIdentity,
  });

  final String accountId;
  final VoidCallback onRetryPhotos;
  final AdminShelterDetailLoaded state;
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
          onRetry: onRetryPhotos,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimens.space4,
          children: [
            Semantics(
              header: true,
              child: ShelterName(
                shelter.request.name,
                verified:
                    verification == RepresentativeVerificationStatus.approved,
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
        IdentityReviewTile(
          title: 'Verificación del representante',
          status: verification?.label ?? 'Sin verificación disponible',
          reason: shelter.verification?.rejectionReason,
          icon: switch (verification) {
            RepresentativeVerificationStatus.approved =>
              Icons.verified_outlined,
            RepresentativeVerificationStatus.rejected => Icons.error_outline,
            _ => Icons.badge_outlined,
          },
          onReview: shelter.canReviewIdentity ? onReviewIdentity : null,
        ),
      ],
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
