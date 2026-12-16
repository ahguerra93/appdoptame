import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/shelter_identity_verification.dart';
import 'cubit/shelter_identity_cubit.dart';
import 'pet_photo_picker.dart';
import 'shelter_onboarding_step.dart';
import 'shelter_photo_picker_button.dart';

class ShelterIdentityScreen extends StatelessWidget {
  const ShelterIdentityScreen({super.key, this.shelterId});

  final String? shelterId;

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
      ),
    );
  }
}

class _ShelterIdentityPage extends StatelessWidget {
  const _ShelterIdentityPage({
    required this.accountId,
    required this.shelterId,
    required this.picker,
  });

  final String accountId;
  final String? shelterId;
  final PetPhotoPicker picker;

  bool _isCurrent(BuildContext context) =>
      context.mounted &&
      ModalRoute.of(context)?.isCurrent == true &&
      ShelterIdentityScreen._accountId(context.read<SessionCubit>()) ==
          accountId;

  void _viewStatus(BuildContext context) {
    if (!_isCurrent(context)) return;
    context.pushReplacementNamed(
      AppRoutes.shelterApprovalName,
      queryParameters: {AppRoutes.shelterRegistrationId: ?shelterId},
    );
  }

  void _onStateChanged(BuildContext context, ShelterIdentityState state) {
    if (state.phase == ShelterIdentityPhase.submitted ||
        state.phase == ShelterIdentityPhase.review) {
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
          child: ShelterOnboardingStep(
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
          'Necesitas un registro de refugio pendiente para verificar tu identidad.',
        ),
        FilledButton(
          onPressed: () => context.goNamed(AppRoutes.shelterOverviewName),
          child: const Text('Volver al registro'),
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
          child: const Text('Ver estado'),
        ),
      ],
      _ => [
        for (final document in ShelterIdentityDocument.values)
          _DocumentSlot(
            document: document,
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

class _DocumentSlot extends StatelessWidget {
  const _DocumentSlot({
    required this.document,
    required this.saved,
    required this.selected,
    required this.onPick,
  });

  final ShelterIdentityDocument document;
  final bool saved;
  final bool selected;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final label = switch (document) {
      ShelterIdentityDocument.photoWithId => 'Foto con ID',
      ShelterIdentityDocument.officialId => 'Identificación oficial',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimens.space8,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        if (saved)
          const Text('Archivo guardado')
        else
          OutlinedButton.icon(
            key: ValueKey(document),
            onPressed: onPick,
            icon: Icon(selected ? Icons.check : Icons.file_upload_outlined),
            label: Text(selected ? 'Cambiar foto' : 'Subir archivo'),
          ),
      ],
    );
  }
}
