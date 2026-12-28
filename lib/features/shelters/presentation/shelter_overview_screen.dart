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
  const ShelterOverviewScreen({super.key, this.shelterId});

  final String? shelterId;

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
      key: ValueKey((accountId, shelterId)),
      create: (_) => getIt<ShelterRegistrationReadinessCubit>(),
      child: _ShelterOverview(shelterId: shelterId),
    );
  }
}

class _ShelterOverview extends StatefulWidget {
  const _ShelterOverview({required this.shelterId});

  final String? shelterId;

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
    context.read<ShelterRegistrationReadinessCubit>().load(
      shelterId: widget.shelterId,
    );
  }

  void _continueRegistration(int? nextStep, String? shelterId) {
    final route = switch (nextStep) {
      0 => AppRoutes.shelterDataName,
      1 => AppRoutes.shelterPhotosName,
      2 => AppRoutes.shelterProfileName,
      3 => AppRoutes.shelterApprovalName,
      _ => null,
    };
    if (route == null) {
      context.go(AppRoutes.home);
    } else {
      context.pushNamed(
        route,
        queryParameters: {AppRoutes.shelterRegistrationId: ?shelterId},
      );
    }
  }

  int? _firstIncompleteStep(ShelterRegistrationReadiness readiness) {
    if (readiness.shelterStatus == ShelterRegistrationStatus.rejected) return 0;
    if (!readiness.shelterDataCompleted) return 0;
    if (!readiness.shelterPhotosCompleted) return 1;
    if (!readiness.profileCompleted) return 2;
    return null;
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        ShelterRegistrationReadinessCubit,
        ShelterRegistrationReadinessState
      >(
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
    if (readiness.registrationComplete) {
      return _overview(
        steps: const ['Tu refugio está activo'],
        completedStepIndexes: const {0},
        actionLabel: 'Ver estado',
        onStart: () => _continueRegistration(3, readiness.shelterId),
      );
    }
    final nextStep = _firstIncompleteStep(readiness);
    return _overview(
      finalStep: readiness.shelterStatus == ShelterRegistrationStatus.rejected
          ? 'Solicitud rechazada'
          : 'Completa el registro',
      currentStepIndex:
          readiness.shelterStatus == ShelterRegistrationStatus.rejected
          ? null
          : nextStep,
      completedStepIndexes: {
        if (readiness.shelterDataCompleted) 0,
        if (readiness.shelterPhotosCompleted) 1,
        if (readiness.profileCompleted) 2,
      },
      actionLabel: readiness.shelterDataCompleted ? 'Continuar' : 'Comenzar',
      onStart: () => _continueRegistration(nextStep, readiness.shelterId),
    );
  }

  Widget _overview({
    String finalStep = 'Completa el registro',
    List<String>? steps,
    int? currentStepIndex,
    Set<int> completedStepIndexes = const {},
    Widget? checklistPlaceholder,
    String actionLabel = 'Comenzar',
    VoidCallback? onStart,
  }) => OnboardingOverviewScreen(
    title: 'Registra tu refugio',
    description: 'Sigue estos pasos para registrar tu refugio en Appdóptame.',
    steps:
        steps ??
        [
          'Completa los datos del refugio',
          'Agrega fotos del refugio',
          'Datos de contacto',
          finalStep,
        ],
    currentStepIndex: currentStepIndex,
    completedStepIndexes: completedStepIndexes,
    checklistPlaceholder: checklistPlaceholder,
    actionLabel: actionLabel,
    onStart: onStart,
  );
}
