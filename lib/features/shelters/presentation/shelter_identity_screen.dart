import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/identity_document_slot.dart';
import '../../../common/widgets/onboarding_step_screen.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/shelter_identity_verification.dart';
import 'cubit/shelter_identity_cubit.dart';
import 'pet_photo_picker.dart';
import 'shelter_photo_picker_button.dart';

class ShelterIdentityScreen extends StatelessWidget {
  const ShelterIdentityScreen({
    super.key,
    this.shelterId,
    this.fromManagement = false,
  });

  final String? shelterId;
  final bool fromManagement;

  static String? _accountId(SessionCubit cubit) => switch (cubit.state) {
    SessionSignedIn(:final account, signingOut: false) => account.id,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final accountId = context.select(_accountId);
    if (accountId == null) return const SizedBox.shrink();

    return BlocProvider(
      key: ValueKey((accountId, shelterId)),
      create: (_) =>
          getIt<ShelterIdentityCubit>(param1: accountId, param2: shelterId)
            ..load(),
      child: _ShelterIdentityPage(
        accountId: accountId,
        shelterId: shelterId,
        picker: getIt<PetPhotoPicker>(),
        fromManagement: fromManagement,
      ),
    );
  }
}

class _ShelterIdentityPage extends StatelessWidget {
  const _ShelterIdentityPage({
    required this.accountId,
    required this.shelterId,
    required this.picker,
    required this.fromManagement,
  });

  final String accountId;
  final String? shelterId;
  final bool fromManagement;
  final PetPhotoPicker picker;

  bool _isCurrent(BuildContext context) =>
      context.mounted &&
      ModalRoute.of(context)?.isCurrent == true &&
      ShelterIdentityScreen._accountId(context.read<SessionCubit>()) ==
          accountId;

  void _viewStatus(BuildContext context) {
    if (!_isCurrent(context)) return;
    if (fromManagement) {
      context.pop();
      return;
    }
    context.pushReplacementNamed(
      AppRoutes.shelterApprovalName,
      queryParameters: {AppRoutes.shelterRegistrationId: ?shelterId},
    );
  }

  void _onStateChanged(BuildContext context, ShelterIdentityState state) {
    if (!fromManagement &&
        (state.phase == ShelterIdentityPhase.submitted ||
            state.phase == ShelterIdentityPhase.review)) {
      _viewStatus(context);
    }
  }

  Future<void> _pickPhoto(
    BuildContext context,
    ShelterIdentityDocument document,
  ) async {
    if (!_isCurrent(context)) return;
    final source = kDebugMode
        ? await showShelterPhotoSources(context)
        : PetPhotoSource.camera;
    if (source == null || !context.mounted || !_isCurrent(context)) return;

    await context.read<ShelterIdentityCubit>().pick(document, () async {
      final photos = await picker.pick(source, 1);
      if (photos.isEmpty || !context.mounted || !_isCurrent(context)) {
        return null;
      }
      return photos.first;
    });
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ShelterIdentityCubit, ShelterIdentityState>(
        listener: _onStateChanged,
        builder: (context, state) => PopScope(
          canPop: !state.busy,
          child: OnboardingStepScreen(
            title: 'Sube tus documentos',
            description:
                'Estos son los documentos que necesitarás para verificar '
                'tu identidad como representante del refugio.',
            canGoBack: !state.busy,
            children: _content(context, state),
          ),
        ),
      );

  List<Widget> _content(BuildContext context, ShelterIdentityState state) {
    final cubit = context.read<ShelterIdentityCubit>();
    return switch (state.phase) {
      ShelterIdentityPhase.loading => const [
        Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Cargando la verificación de identidad',
          ),
        ),
      ],
      ShelterIdentityPhase.loadFailed => [
        const Text('No pudimos cargar la verificación de identidad.'),
        FilledButton(onPressed: cubit.load, child: const Text('Reintentar')),
      ],
      ShelterIdentityPhase.unavailable => [
        const Text(
          'No encontramos un refugio disponible para verificar tu identidad.',
        ),
        FilledButton(
          onPressed: fromManagement
              ? () => _viewStatus(context)
              : () => context.goNamed(AppRoutes.shelterOverviewName),
          child: Text(fromManagement ? 'Volver' : 'Volver al registro'),
        ),
      ],
      ShelterIdentityPhase.review || ShelterIdentityPhase.submitted => [
        Text(
          state.status == ShelterIdentityStatus.approved
              ? 'Tu identidad ya fue verificada.'
              : 'Recibimos tus documentos. Tu identidad está en revisión.',
        ),
        FilledButton(
          onPressed: () => _viewStatus(context),
          child: Text(fromManagement ? 'Volver a solicitudes' : 'Ver estado'),
        ),
      ],
      _ => [
        for (final document in ShelterIdentityDocument.values)
          IdentityDocumentSlot(
            label: switch (document) {
              ShelterIdentityDocument.photoWithId => 'Foto con ID',
              ShelterIdentityDocument.officialId => 'Identificación oficial',
            },
            uploadButtonKey: ValueKey(document),
            saved: state.saved.contains(document),
            selected: state.selected.contains(document),
            onPick: state.canPick && !state.saved.contains(document)
                ? () => _pickPhoto(context, document)
                : null,
          ),
        if (state.phase == ShelterIdentityPhase.pickFailed)
          const Text(
            'No pudimos preparar la foto. Elige otra e inténtalo de nuevo.',
          ),
        if (state.phase == ShelterIdentityPhase.submitFailed)
          const Text(
            'No pudimos enviar tus documentos. Puedes reintentar el envío.',
          ),
        if (state.busy)
          Center(
            child: CircularProgressIndicator(
              semanticsLabel: state.phase == ShelterIdentityPhase.picking
                  ? 'Preparando foto'
                  : 'Enviando documentos',
            ),
          ),
        FilledButton(
          onPressed: state.canSubmit ? cubit.submit : null,
          child: Text(
            state.phase == ShelterIdentityPhase.submitFailed
                ? 'Reintentar'
                : 'Continuar',
          ),
        ),
      ],
    };
  }
}
