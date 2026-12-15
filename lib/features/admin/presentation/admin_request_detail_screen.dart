import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../di/di.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../../pets/presentation/preview_card.dart';
import '../domain/admin_shelter_request.dart';
import 'admin_shelter_labels.dart';
import 'cubit/admin_shelter_detail_cubit.dart';

class AdminRequestDetailScreen extends StatelessWidget {
  const AdminRequestDetailScreen({required this.requestId, super.key});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        if (state is! SessionSignedIn ||
            state.access?.allows(AccountPermission.admin) != true) {
          return const SizedBox.shrink();
        }

        return BlocProvider(
          key: ValueKey((state.account.id, requestId)),
          create: (_) =>
              getIt<AdminShelterDetailCubit>(param1: requestId)..refresh(),
          child: const _AdminRequestDetailContent(),
        );
      },
    );
  }
}

class _AdminRequestDetailContent extends StatelessWidget {
  const _AdminRequestDetailContent();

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
                            state: state,
                            onApprove: cubit.approve,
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
  const _ShelterDetails({required this.state, required this.onApprove});

  final AdminShelterDetailLoaded state;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shelter = state.shelter;
    final verification = shelter.verificationStatus;
    final canApprove =
        verification == RepresentativeVerificationStatus.approved &&
        state.approval != AdminShelterApproval.saving &&
        state.approval != AdminShelterApproval.saved;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimens.space16,
      children: [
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
                _DetailField(label: 'Correo', value: shelter.contactEmail),
                _DetailField(label: 'Teléfono', value: shelter.phone),
                _DetailField(
                  label: 'Dirección',
                  value: '${shelter.address}, ${shelter.request.city}',
                ),
                if (shelter.postalCode case final code?)
                  _DetailField(label: 'Código postal', value: code),
                _DetailField(
                  label: 'Verificación del representante',
                  value: verification?.label ?? 'Sin verificación disponible',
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
        if (state.approval == AdminShelterApproval.conflict)
          const Text(
            'Actualizamos la solicitud. Revisa su estado antes de continuar.',
          ),
        if (state.approval == AdminShelterApproval.failed)
          const Text('No pudimos aprobar la solicitud. Inténtalo de nuevo.'),
        if (shelter.request.status == AdminShelterStatus.pending) ...[
          if (verification != RepresentativeVerificationStatus.approved)
            const Text('El representante necesita una verificación aprobada.'),
          if (state.approval == AdminShelterApproval.saving)
            const LinearProgressIndicator(
              semanticsLabel: 'Aprobando solicitud',
            ),
          FilledButton(
            onPressed: canApprove ? onApprove : null,
            child: const Text('Aprobar'),
          ),
        ],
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
