import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../common/domain/adoption_status.dart';
import '../../../common/widgets/onboarding_overview_screen.dart';
import '../../../common/widgets/onboarding_step_screen.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/adoption_request_readiness.dart';
import 'cubit/adoption_request_readiness_cubit.dart';

class AdoptionOverviewScreen extends StatelessWidget {
  const AdoptionOverviewScreen({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context) {
    final accountId = context.select(
      (SessionCubit cubit) => switch (cubit.state) {
        SessionSignedIn(:final account, signingOut: false) => account.id,
        _ => null,
      },
    );
    if (accountId == null) return const SizedBox.shrink();

    final scope = (accountId: accountId, petId: petId);
    return BlocProvider(
      key: ValueKey(scope),
      create: (_) => getIt<AdoptionRequestReadinessCubit>(param1: scope),
      child: _AdoptionOverview(petId: petId),
    );
  }
}

enum _AdoptionStep { profile, identity, decision, trial }

class _AdoptionOverview extends StatefulWidget {
  const _AdoptionOverview({required this.petId});

  final String petId;

  @override
  State<_AdoptionOverview> createState() => _AdoptionOverviewState();
}

class _AdoptionOverviewState extends State<_AdoptionOverview> {
  bool _isCurrent = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final wasCurrent = _isCurrent;
    _isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    if (_isCurrent && !wasCurrent) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isCurrent) _loadReadiness();
      });
    }
  }

  void _loadReadiness() {
    context.read<AdoptionRequestReadinessCubit>().load();
  }

  void _openProfile() {
    context.pushNamed(
      AppRoutes.completeProfileName,
      pathParameters: {AppRoutes.petId: widget.petId},
    );
  }

  void _openIdentity(String requestId) {
    context.pushNamed(
      AppRoutes.idVerificationName,
      pathParameters: {AppRoutes.petId: widget.petId},
      queryParameters: {AppRoutes.adoptionRequestId: requestId},
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AdoptionRequestReadinessCubit, AdoptionRequestReadinessState>(
        builder: (context, state) => switch (state) {
          AdoptionRequestReadinessLoading() => _overview(
            checklistPlaceholder: const Column(
              children: [
                CircularProgressIndicator(),
                SizedBox(height: AppDimens.space16),
                Text('Cargando el progreso de tu solicitud…'),
              ],
            ),
          ),
          AdoptionRequestReadinessFailure() => _overview(
            checklistPlaceholder: const Text(
              'No pudimos cargar el progreso de tu solicitud.',
              textAlign: TextAlign.center,
            ),
            actionLabel: 'Reintentar',
            onStart: _loadReadiness,
          ),
          AdoptionRequestReadinessLoaded(:final readiness) => _loadedOverview(
            readiness,
          ),
        },
      );

  void _goHome() => context.go(AppRoutes.home);

  Widget _loadedOverview(AdoptionRequestReadiness readiness) {
    final status = readiness.requestStatus;
    final requestId = readiness.requestId;
    final awaitingIdentity = status == AdoptionStatus.awaitingVerification;
    final needsCorrection =
        awaitingIdentity &&
        readiness.identityStatus == AdoptionIdentityStatus.rejected;
    final underReview =
        awaitingIdentity && readiness.identitySubmitted && !needsCorrection;
    if (status == AdoptionStatus.rejected) {
      final reason = readiness.rejectionReason?.trim();
      return OnboardingStepScreen(
        title: 'Solicitud rechazada',
        description: reason == null || reason.isEmpty
            ? 'Tu solicitud de adopción fue rechazada.'
            : 'Motivo: $reason',
        children: [
          FilledButton(
            onPressed: _openProfile,
            child: const Text('Iniciar nueva solicitud'),
          ),
        ],
      );
    }
    if (underReview || status == AdoptionStatus.pending) {
      return OnboardingStepScreen(
        title: 'En espera de aprobación',
        description: underReview
            ? 'Verificación de identidad en revisión'
            : 'En espera de la decisión del refugio',
        children: [
          FilledButton(
            onPressed: _goHome,
            child: const Text('Volver a inicio'),
          ),
        ],
      );
    }

    final currentStep = switch (status) {
      AdoptionStatus.awaitingVerification when !readiness.profileCompleted =>
        _AdoptionStep.profile,
      AdoptionStatus.awaitingVerification => _AdoptionStep.identity,
      AdoptionStatus.inProgress => _AdoptionStep.trial,
      _ => null,
    };

    final (actionLabel, onStart) = switch (status) {
      AdoptionStatus.rejected ||
      AdoptionStatus.cancelled => ('Iniciar nueva solicitud', _openProfile),
      AdoptionStatus.awaitingVerification
          when currentStep == _AdoptionStep.profile =>
        ('Comenzar', _openProfile),
      AdoptionStatus.awaitingVerification when requestId != null => (
        needsCorrection ? 'Corregir documentos' : 'Continuar',
        () => _openIdentity(requestId),
      ),
      _ => ('Continuar', null),
    };

    final correctionReason = readiness.identityRejectionReason?.trim();
    return _overview(
      title: status == AdoptionStatus.rejected
          ? 'Solicitud de adopción'
          : '¡Felicidades!',
      currentStep: currentStep,
      completedSteps: {
        if (readiness.profileCompleted) _AdoptionStep.profile,
        if (readiness.identityVerified) _AdoptionStep.identity,
        if (status == AdoptionStatus.inProgress ||
            status == AdoptionStatus.completed ||
            status == AdoptionStatus.cancelled)
          _AdoptionStep.decision,
        if (status == AdoptionStatus.completed) _AdoptionStep.trial,
      },
      identityLabel: needsCorrection
          ? 'Corrige tus documentos'
          : 'Sube tus documentos y verifica tu identidad ✍️',
      decisionLabel: switch (status) {
        AdoptionStatus.inProgress ||
        AdoptionStatus.completed ||
        AdoptionStatus.cancelled => 'Solicitud aprobada',
        AdoptionStatus.rejected => 'Solicitud rechazada',
        AdoptionStatus.closedUnavailable => 'Mascota no disponible',
        _ => 'Espera a que tu solicitud se apruebe ✅',
      },
      trialLabel: switch (status) {
        AdoptionStatus.completed => 'Adopción completada',
        AdoptionStatus.cancelled => 'Periodo de prueba cancelado',
        _ => 'Periodo de prueba 🐶❤️',
      },
      correctionReason: needsCorrection ? correctionReason : null,
      actionLabel: actionLabel,
      onStart: onStart,
    );
  }

  Widget _overview({
    String title = '¡Felicidades!',
    _AdoptionStep? currentStep,
    Set<_AdoptionStep> completedSteps = const {},
    String identityLabel = 'Sube tus documentos y verifica tu identidad ✍️',
    String decisionLabel = 'Espera a que tu solicitud se apruebe ✅',
    String trialLabel = 'Periodo de prueba 🐶❤️',
    String? correctionReason,
    Widget? checklistPlaceholder,
    String actionLabel = 'Comenzar',
    VoidCallback? onStart,
  }) => OnboardingOverviewScreen(
    title: title,
    description: [
      'Sigue estos pasos para pronto estar con tu huellita.',
      if (correctionReason != null && correctionReason.isNotEmpty)
        correctionReason,
    ].join('\n\n'),
    steps: ['Completa tus datos 👀', identityLabel, decisionLabel, trialLabel],
    currentStepIndex: currentStep?.index,
    completedStepIndexes: {for (final step in completedSteps) step.index},
    checklistPlaceholder: checklistPlaceholder,
    actionLabel: actionLabel,
    onStart: onStart,
  );
}
