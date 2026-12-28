import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/onboarding_step_screen.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../../auth/domain/account_access.dart';
import '../domain/shelter_registration_readiness.dart';
import 'cubit/shelter_registration_readiness_cubit.dart';
import 'shelter_verification_banner.dart';

enum ShelterApprovalOrigin { registrationCompleted }

class ShelterApprovalScreen extends StatelessWidget {
  const ShelterApprovalScreen({
    super.key,
    this.shelterId,
    this.justCompletedRegistration = false,
  });

  final String? shelterId;
  final bool justCompletedRegistration;

  @override
  Widget build(BuildContext context) => BlocProvider(
    key: ValueKey(shelterId),
    create: (_) =>
        getIt<ShelterRegistrationReadinessCubit>()..load(shelterId: shelterId),
    child: _ApprovalContent(
      shelterId: shelterId,
      justCompletedRegistration: justCompletedRegistration,
    ),
  );
}

class _ApprovalContent extends StatefulWidget {
  const _ApprovalContent({
    required this.shelterId,
    required this.justCompletedRegistration,
  });

  final String? shelterId;
  final bool justCompletedRegistration;

  @override
  State<_ApprovalContent> createState() => _ApprovalContentState();
}

class _ApprovalContentState extends State<_ApprovalContent> {
  bool _opening = false;

  Future<void> _refresh() => context
      .read<ShelterRegistrationReadinessCubit>()
      .load(shelterId: widget.shelterId);

  Future<void> _openShelter({String? verifyShelterId}) async {
    if (_opening) return;
    final session = context.read<SessionCubit>();
    final current = session.state;
    if (current is! SessionSignedIn || current.signingOut) return;
    final accountId = current.account.id;
    setState(() => _opening = true);
    try {
      await session.refreshAccess();
      if (!mounted || ModalRoute.isCurrentOf(context) != true) return;
      if (session.state
          case SessionSignedIn(:final account, :final access, signingOut: false)
          when account.id == accountId &&
              access?.allows(AccountPermission.manageShelters) == true) {
        if (verifyShelterId case final id?) {
          await context.pushNamed<void>(
            AppRoutes.managedShelterVerificationName,
            queryParameters: {AppRoutes.shelterRegistrationId: id},
          );
          if (mounted) await _refresh();
        } else {
          context.go(
            AppRoutes.shelterRequests,
            extra: widget.justCompletedRegistration
                ? ShelterApprovalOrigin.registrationCompleted
                : null,
          );
        }
      } else if (session.state case SessionSignedIn(:final access)
          when access?.incompleteShelterId != null) {
        context.go(AppRoutes.shelterRequests);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No pudimos abrir tu refugio. Inténtalo de nuevo.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShelterRegistrationReadinessCubit>().state;
    return switch (state) {
      ShelterRegistrationReadinessLoading() => const OnboardingStepScreen(
        title: 'Estado del registro',
        description: '',
        children: [Center(child: CircularProgressIndicator())],
      ),
      ShelterRegistrationReadinessFailure() => OnboardingStepScreen(
        title: 'Estado del registro',
        description: 'No pudimos consultar el estado de tu refugio.',
        children: [
          FilledButton(onPressed: _refresh, child: const Text('Reintentar')),
        ],
      ),
      ShelterRegistrationReadinessLoaded(:final readiness) => _status(
        context,
        readiness,
      ),
    };
  }

  Widget _status(BuildContext context, ShelterRegistrationReadiness readiness) {
    if (!readiness.registrationComplete) {
      return OnboardingStepScreen(
        title: readiness.shelterStatus == ShelterRegistrationStatus.rejected
            ? 'Solicitud rechazada'
            : 'Completa el registro',
        description: 'Consulta los datos del registro de tu refugio.',
        children: [
          FilledButton(
            onPressed: () => context.goNamed(
              AppRoutes.shelterOverviewName,
              queryParameters: {
                AppRoutes.shelterRegistrationId: ?readiness.shelterId,
              },
            ),
            child: const Text('Ver registro'),
          ),
        ],
      );
    }

    final shelterId = readiness.shelterId;
    return OnboardingStepScreen(
      title: 'Tu refugio está activo',
      description: 'Ya apareces en el directorio y puedes publicar mascotas.',
      statusIcon: Icons.check_circle_outline,
      children: [
        FilledButton(
          onPressed: _opening ? null : _openShelter,
          child: const Text('Continuar'),
        ),
        if (shelterId != null && !readiness.identityVerified)
          ShelterVerificationBanner(
            status: readiness.identityStatus,
            onVerify: _opening
                ? null
                : () => _openShelter(verifyShelterId: shelterId),
          ),
      ],
    );
  }
}
