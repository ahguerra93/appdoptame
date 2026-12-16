import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../common/widgets/onboarding_overview_screen.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/shelter_registration_readiness.dart';
import 'cubit/shelter_registration_readiness_cubit.dart';

class ShelterOverviewScreen extends StatelessWidget {
  const ShelterOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accountId = context.select(
      (SessionCubit cubit) => switch (cubit.state) {
        SessionSignedIn(:final account, signingOut: false) => account.id,
        _ => null,
      },
    );
    if (accountId == null) return const SizedBox.shrink();

    return BlocProvider(
      key: ValueKey(accountId),
      create: (_) => getIt<ShelterRegistrationReadinessCubit>(),
      child: const _ShelterOverview(),
    );
  }
}

class _ShelterOverview extends StatefulWidget {
  const _ShelterOverview();

  @override
  State<_ShelterOverview> createState() => _ShelterOverviewState();
}

class _ShelterOverviewState extends State<_ShelterOverview> {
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
    context.read<ShelterRegistrationReadinessCubit>().load();
  }

  void _continueRegistration(int? nextStep, String? shelterId) {
    final route = switch (nextStep) {
      0 => AppRoutes.shelterProfileName,
      1 => AppRoutes.shelterDataName,
      2 => AppRoutes.shelterVerificationName,
      _ => null,
    };
    if (route == null) {
      context.go(AppRoutes.home);
    } else {
      context.pushNamed(
        route,
        queryParameters: {
          if (nextStep == 2 && shelterId != null)
            AppRoutes.shelterRegistrationId: shelterId,
        },
      );
    }
  }

  int? _firstIncompleteStep(ShelterRegistrationReadiness readiness) {
    if (!readiness.profileCompleted) return 0;
    if (!readiness.shelterDataCompleted || !readiness.shelterPhotosCompleted) {
      return 1;
    }
    if (!readiness.identityVerified) return 2;
    return null;
  }

  int? _currentStep(ShelterRegistrationReadiness readiness, int? nextStep) {
    if (readiness.shelterStatus
        case ShelterRegistrationStatus.approved ||
            ShelterRegistrationStatus.rejected) {
      return null;
    }
    return nextStep ?? (readiness.readyForReview ? 3 : null);
  }

  String _approvalLabel(ShelterRegistrationReadiness readiness) =>
      switch (readiness.shelterStatus) {
        ShelterRegistrationStatus.approved => 'Refugio aprobado',
        ShelterRegistrationStatus.rejected => 'Solicitud rechazada',
        _ when readiness.readyForReview => 'En espera de aprobación',
        _ => 'Espera la aprobación',
      };

  void _showPendingReview(
    BuildContext context,
    ShelterRegistrationReadinessState state,
  ) {
    if (state case ShelterRegistrationReadinessLoaded(:final readiness)
        when _isCurrent && readiness.identityUnderReview) {
      context.pushReplacementNamed(
        AppRoutes.shelterApprovalName,
        queryParameters: {
          AppRoutes.shelterRegistrationId: ?readiness.shelterId,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<
        ShelterRegistrationReadinessCubit,
        ShelterRegistrationReadinessState
      >(
        listener: _showPendingReview,
        builder: (context, state) => switch (state) {
          ShelterRegistrationReadinessLoading() => _overview(
            checklistPlaceholder: const Column(
              children: [
                CircularProgressIndicator(),
                SizedBox(height: AppDimens.space16),
                Text('Cargando el progreso de tu registro…'),
              ],
            ),
          ),
          ShelterRegistrationReadinessFailure() => _overview(
            checklistPlaceholder: const Text(
              'No pudimos cargar el progreso de tu registro.',
              textAlign: TextAlign.center,
            ),
            actionLabel: 'Reintentar',
            onStart: _loadReadiness,
          ),
          ShelterRegistrationReadinessLoaded(:final readiness) =>
            _loadedOverview(readiness),
        },
      );

  Widget _loadedOverview(ShelterRegistrationReadiness readiness) {
    final nextStep = _firstIncompleteStep(readiness);
    return _overview(
      approvalLabel: _approvalLabel(readiness),
      currentStepIndex: _currentStep(readiness, nextStep),
      completedStepIndexes: {
        if (readiness.profileCompleted) 0,
        if (readiness.shelterDataCompleted && readiness.shelterPhotosCompleted)
          1,
        if (readiness.identityVerified) 2,
        if (readiness.shelterStatus == ShelterRegistrationStatus.approved) 3,
      },
      actionLabel: readiness.profileCompleted ? 'Continuar' : 'Comenzar',
      onStart: () => _continueRegistration(nextStep, readiness.shelterId),
    );
  }

  Widget _overview({
    String approvalLabel = 'Espera la aprobación',
    int? currentStepIndex,
    Set<int> completedStepIndexes = const {},
    Widget? checklistPlaceholder,
    String actionLabel = 'Comenzar',
    VoidCallback? onStart,
  }) => OnboardingOverviewScreen(
    title: 'Registra tu refugio',
    description: 'Sigue estos pasos para registrar tu refugio en Appdóptame.',
    steps: [
      'Completa tu perfil',
      'Completa los datos y fotos del refugio',
      'Verifica tu identidad',
      approvalLabel,
    ],
    currentStepIndex: currentStepIndex,
    completedStepIndexes: completedStepIndexes,
    checklistPlaceholder: checklistPlaceholder,
    actionLabel: actionLabel,
    onStart: onStart,
  );
}
