import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/identity_document_slot.dart';
import '../../../common/widgets/onboarding_step_screen.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../../shelters/presentation/pet_photo_picker.dart';
import '../../shelters/presentation/shelter_photo_picker_button.dart';
import '../domain/adoption_identity_verification.dart';
import 'cubit/adoption_identity_cubit.dart';

class IdVerificationScreen extends StatelessWidget {
  const IdVerificationScreen({
    super.key,
    required this.petId,
    required this.requestId,
  });

  final String petId;
  final String requestId;

  static String? _accountId(SessionCubit cubit) => switch (cubit.state) {
    SessionSignedIn(:final account, signingOut: false) => account.id,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final accountId = context.select(_accountId);
    if (accountId == null) return const SizedBox.shrink();

    final scope = (accountId: accountId, petId: petId, requestId: requestId);
    return BlocProvider(
      key: ValueKey(scope),
      create: (_) => getIt<AdoptionIdentityCubit>(param1: scope)..load(),
      child: _IdentityCapture(scope: scope, picker: getIt<PetPhotoPicker>()),
    );
  }
}

class _IdentityCapture extends StatelessWidget {
  const _IdentityCapture({required this.scope, required this.picker});

  final AdoptionIdentityScope scope;
  final PetPhotoPicker picker;

  bool _isCurrent(BuildContext context) =>
      context.mounted &&
      ModalRoute.isCurrentOf(context) == true &&
      IdVerificationScreen._accountId(context.read<SessionCubit>()) ==
          scope.accountId;

  void _completeProfile(BuildContext context) {
    if (!_isCurrent(context)) return;

    context.goNamed(
      AppRoutes.completeProfileName,
      pathParameters: {AppRoutes.petId: scope.petId},
    );
  }

  void _viewStatus(BuildContext context) {
    if (!_isCurrent(context)) return;

    context.goNamed(
      AppRoutes.adoptionOverviewName,
      pathParameters: {AppRoutes.petId: scope.petId},
    );
  }

  void _onStateChanged(BuildContext context, AdoptionIdentityState state) {
    if (state.phase == AdoptionIdentityPhase.submitted) _viewStatus(context);
  }

  Future<void> _pickPhoto(
    BuildContext context,
    AdoptionIdentityDocument document,
  ) async {
    if (!_isCurrent(context)) return;

    final source = kDebugMode
        ? await showShelterPhotoSources(context)
        : PetPhotoSource.camera;
    if (source == null || !context.mounted || !_isCurrent(context)) return;

    await context.read<AdoptionIdentityCubit>().pick(document, () async {
      final photos = await picker.pick(source, 1);
      if (photos.isEmpty || !context.mounted || !_isCurrent(context)) {
        return null;
      }
      return photos.first.jpeg;
    });
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<AdoptionIdentityCubit, AdoptionIdentityState>(
        listener: _onStateChanged,
        builder: (context, state) => PopScope(
          canPop: !state.busy,
          child: OnboardingStepScreen(
            title: 'Sube tus documentos',
            description:
                'Para verificar tu identidad, toma una selfie sosteniendo tu '
                'identificación y una foto de tu identificación oficial.',
            canGoBack: !state.busy,
            children: _content(context, state),
          ),
        ),
      );

  List<Widget> _content(BuildContext context, AdoptionIdentityState state) {
    final cubit = context.read<AdoptionIdentityCubit>();
    final reason = state.rejectionReason?.trim();
    return switch (state.phase) {
      AdoptionIdentityPhase.loading => const [
        Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Cargando la verificación de identidad',
          ),
        ),
      ],
      AdoptionIdentityPhase.loadFailed => [
        const Text('No pudimos cargar la verificación de identidad.'),
        FilledButton(onPressed: cubit.load, child: const Text('Reintentar')),
      ],
      AdoptionIdentityPhase.unavailable => const [
        Text('Esta solicitud de adopción no está disponible.'),
      ],
      AdoptionIdentityPhase.profileIncomplete => [
        const Text('Completa tus datos antes de verificar tu identidad.'),
        FilledButton(
          onPressed: () => _completeProfile(context),
          child: const Text('Completa tus datos'),
        ),
      ],
      AdoptionIdentityPhase.correction => [
        const Text('El refugio te pidió corregir tus documentos.'),
        if (reason != null && reason.isNotEmpty) Text(reason),
        FilledButton(
          onPressed: cubit.correct,
          child: const Text('Corregir documentos'),
        ),
      ],
      AdoptionIdentityPhase.review ||
      AdoptionIdentityPhase.status ||
      AdoptionIdentityPhase.submitted => [
        Text(
          state.phase == AdoptionIdentityPhase.status
              ? 'Consulta el estado de tu solicitud de adopción.'
              : 'Recibimos tus documentos. Tu identidad está en revisión.',
        ),
        FilledButton(
          onPressed: () => _viewStatus(context),
          child: const Text('Ver estado'),
        ),
      ],
      _ => [
        for (final document in AdoptionIdentityDocument.values)
          IdentityDocumentSlot(
            label: switch (document) {
              AdoptionIdentityDocument.photoWithId => 'Foto con ID',
              AdoptionIdentityDocument.officialId => 'Identificación oficial',
            },
            uploadButtonKey: ValueKey(document),
            saved: state.saved.contains(document),
            selected: state.selected.contains(document),
            onPick: state.canPick && !state.saved.contains(document)
                ? () => _pickPhoto(context, document)
                : null,
          ),
        if (state.phase == AdoptionIdentityPhase.pickFailed)
          const Text(
            'No pudimos preparar la foto. Elige otra e inténtalo de nuevo.',
          ),
        if (state.phase == AdoptionIdentityPhase.submitFailed)
          const Text(
            'No pudimos enviar tus documentos. Puedes reintentar el envío.',
          ),
        if (state.busy)
          Center(
            child: CircularProgressIndicator(
              semanticsLabel: state.phase == AdoptionIdentityPhase.picking
                  ? 'Preparando foto'
                  : 'Enviando documentos',
            ),
          ),
        FilledButton(
          onPressed: state.canSubmit ? cubit.submit : null,
          child: Text(
            state.phase == AdoptionIdentityPhase.submitFailed
                ? 'Reintentar'
                : 'Continuar',
          ),
        ),
      ],
    };
  }
}
