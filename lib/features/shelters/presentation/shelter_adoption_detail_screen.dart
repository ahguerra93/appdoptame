import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../common/rejection_dialog.dart';
import '../../../common/widgets/identity_review_tile.dart';
import '../../../common/domain/adoption_status.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../../pets/presentation/preview_card.dart';
import '../domain/shelter_adoption.dart';
import 'cubit/shelter_adoption_detail_cubit.dart';
import 'shelter_adoption_status_label.dart';

class ShelterAdoptionDetailScreen extends StatelessWidget {
  const ShelterAdoptionDetailScreen({required this.adoptionId, super.key});

  final String adoptionId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        if (state is! SessionSignedIn ||
            state.access?.allows(AccountPermission.manageShelters) != true) {
          return const SizedBox.shrink();
        }

        final accountId = state.account.id;
        return BlocProvider(
          key: ValueKey((accountId, adoptionId)),
          create: (_) => getIt<ShelterAdoptionDetailCubit>(
            param1: accountId,
            param2: adoptionId,
          )..load(),
          child: const _AdoptionDetailContent(),
        );
      },
    );
  }
}

class _AdoptionDetailContent extends StatefulWidget {
  const _AdoptionDetailContent();

  @override
  State<_AdoptionDetailContent> createState() => _AdoptionDetailContentState();
}

class _AdoptionDetailContentState extends State<_AdoptionDetailContent> {
  var _branchVisible = false;
  var _rejecting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _branchVisible = TickerMode.valuesOf(context).enabled;
    if (context.read<ShelterAdoptionDetailCubit>().state.saveStatus ==
        ShelterAdoptionSaveStatus.saved) {
      _returnToList();
    }
  }

  void _returnToList() {
    if (!_branchVisible) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _branchVisible &&
          ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    });
  }

  void _decide(ShelterAdoptionDecision decision) {
    context.read<ShelterAdoptionDetailCubit>().decide(decision);
  }

  Future<void> _reject() async {
    final cubit = context.read<ShelterAdoptionDetailCubit>();
    _rejecting = true;
    await showRejectionDialog(
      context,
      submit: (reason, identityRelated) async {
        await cubit.decide(
          ShelterAdoptionDecision.reject,
          reason: reason,
          identityRelated: identityRelated,
        );
        return cubit.state.saveStatus == ShelterAdoptionSaveStatus.saved;
      },
    );
    _rejecting = false;
    if (mounted && cubit.state.saveStatus == ShelterAdoptionSaveStatus.saved) {
      _returnToList();
    }
  }

  Future<void> _openIdentityReview() async {
    final cubit = context.read<ShelterAdoptionDetailCubit>();
    final path = GoRouterState.of(context).uri.path;
    final refresh = await context.push<bool>(
      '$path/${AppRoutes.shelterAdopterIdentity}',
    );
    if (mounted && refresh == true) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ShelterAdoptionDetailCubit, ShelterAdoptionDetailState>(
      listenWhen: (_, state) =>
          state.saveStatus == ShelterAdoptionSaveStatus.saved,
      listener: (_, _) {
        if (!_rejecting) _returnToList();
      },
      builder: (context, state) {
        final saving = state.saveStatus == ShelterAdoptionSaveStatus.saving;
        final actionsDisabled =
            saving || state.saveStatus == ShelterAdoptionSaveStatus.saved;
        return PopScope(
          canPop: !saving,
          child: Scaffold(
            appBar: AppBar(
              leading: const BackButton(),
              title: const Text('Solicitud de adopción'),
            ),
            body: SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppDimens.space16),
                    child: switch (state.status) {
                      ShelterAdoptionDetailStatus.loading => const Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: 'Cargando solicitud',
                        ),
                      ),
                      ShelterAdoptionDetailStatus.loaded => _buildAdoption(
                        context,
                        state,
                        actionsDisabled,
                      ),
                      ShelterAdoptionDetailStatus.unavailable => _buildMessage(
                        context,
                        'No tienes un refugio con el registro completo.',
                      ),
                      ShelterAdoptionDetailStatus.notFound => const Text(
                        'Esta solicitud ya no está disponible.',
                      ),
                      ShelterAdoptionDetailStatus.failed => _buildMessage(
                        context,
                        'No pudimos cargar la solicitud.',
                      ),
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessage(BuildContext context, String message) {
    return Column(
      children: [
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: AppDimens.space16),
        FilledButton(
          onPressed: context.read<ShelterAdoptionDetailCubit>().load,
          child: const Text('Reintentar'),
        ),
      ],
    );
  }

  Widget _buildAdoption(
    BuildContext context,
    ShelterAdoptionDetailState state,
    bool actionsDisabled,
  ) {
    final adoption = state.adoption!;
    final textTheme = Theme.of(context).textTheme;
    final deadline = adoption.reviewDueAt?.toLocal();
    final awaitingVerification =
        adoption.status == AdoptionStatus.awaitingVerification;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            adoption.petName.isEmpty ? 'Perro no disponible' : adoption.petName,
            style: textTheme.headlineLarge,
          ),
        ),
        Text(adoption.status.label),
        if (adoption.status == AdoptionStatus.inProgress && deadline != null)
          Text('Fecha límite de revisión: ${_formatDate(deadline)}'),
        const SizedBox(height: AppDimens.space24),
        PreviewCardSurface(
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppDimens.space16,
              children: [
                Semantics(
                  header: true,
                  child: Text('Solicitante', style: textTheme.titleLarge),
                ),
                _ApplicantField(label: 'Nombre', value: adoption.applicantName),
                if (awaitingVerification)
                  const Text(
                    'El número celular y la ciudad estarán disponibles al '
                    'aprobar la verificación de identidad.',
                  )
                else ...[
                  _ApplicantField(
                    label: 'Número celular',
                    value: adoption.applicantPhone,
                  ),
                  _ApplicantField(
                    label: 'Ciudad',
                    value: adoption.applicantCity,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppDimens.space24),
        if (awaitingVerification) ...[
          IdentityReviewTile(
            title: 'Verificación de identidad',
            status: 'En espera de verificación',
            icon: Icons.badge_outlined,
            onReview: actionsDisabled ? null : _openIdentityReview,
          ),
          const SizedBox(height: AppDimens.space24),
        ],
        if (state.saveStatus == ShelterAdoptionSaveStatus.saving)
          const LinearProgressIndicator(semanticsLabel: 'Guardando decisión'),
        if (state.saveStatus == ShelterAdoptionSaveStatus.failed)
          const Text('No pudimos guardar la decisión. Intenta de nuevo.'),
        if (state.saveStatus == ShelterAdoptionSaveStatus.conflicted)
          const Text(
            'La decisión no se pudo aplicar. Revisa el estado actual.',
          ),
        if (adoption.status == AdoptionStatus.pending) ...[
          FilledButton(
            onPressed: actionsDisabled
                ? null
                : () => _decide(ShelterAdoptionDecision.approve),
            child: const Text('Aprobar'),
          ),
          const SizedBox(height: AppDimens.space8),
          OutlinedButton(
            onPressed: actionsDisabled ? null : _reject,
            child: const Text('Rechazar'),
          ),
        ],
        if (adoption.status == AdoptionStatus.inProgress)
          FilledButton(
            onPressed: actionsDisabled
                ? null
                : () => _decide(ShelterAdoptionDecision.complete),
            child: const Text('Finalizar adopción'),
          ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}

class _ApplicantField extends StatelessWidget {
  const _ApplicantField({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final display = value?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimens.space4,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        Text(
          display == null || display.isEmpty ? 'Sin información' : display,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
