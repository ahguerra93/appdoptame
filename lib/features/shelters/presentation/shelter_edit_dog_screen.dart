import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../common/widgets/pet_form_page.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import 'cubit/edit_pet_cubit.dart';
import 'shelter_dog_form.dart';
import 'shelter_pet_cover.dart';

class ShelterEditDogScreen extends StatelessWidget {
  const ShelterEditDogScreen({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    if (session is! SessionSignedIn ||
        session.access?.allows(AccountPermission.manageShelters) != true) {
      return const SizedBox.shrink();
    }

    final accountId = session.account.id;
    return BlocProvider(
      key: ValueKey((accountId, petId)),
      create: (_) =>
          getIt<EditPetCubit>(param1: accountId, param2: petId)..load(),
      child: _EditDogPage(accountId: accountId, petId: petId),
    );
  }
}

class _EditDogPage extends StatelessWidget {
  const _EditDogPage({required this.accountId, required this.petId});

  final String accountId;
  final String petId;

  Future<void> _onStateChanged(BuildContext context, EditPetState state) async {
    if (state is! EditPetSubmitted) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return;

    final messenger = ScaffoldMessenger.of(context);
    context.goNamed(
      AppRoutes.shelterDogDetailName,
      pathParameters: {AppRoutes.shelterPetId: petId},
      // Create a fresh detail loader even when this edit was opened by deep link.
      extra: UniqueKey(),
    );
    await route.completed;
    if (state.changed && messenger.mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Perro actualizado.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<EditPetCubit, EditPetState>(
        listener: _onStateChanged,
        builder: (context, state) => switch (state) {
          EditPetFormReady() => _buildForm(context, state),
          EditPetSubmitted() => const SizedBox.shrink(),
          _ => PetFormPage(
            onBack: context.pop,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppDimens.space16),
                child: _buildLoadStatus(context, state),
              ),
            ),
          ),
        },
      );

  Widget _buildLoadStatus(BuildContext context, EditPetState state) =>
      switch (state) {
        EditPetLoading() => const CircularProgressIndicator(
          semanticsLabel: 'Cargando perro para editar',
        ),
        EditPetLoadFailed() => Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppDimens.space16,
          children: [
            const Text('No pudimos cargar el perro para editar.'),
            FilledButton(
              onPressed: context.read<EditPetCubit>().load,
              child: const Text('Reintentar'),
            ),
          ],
        ),
        _ => const Text('El perro no está disponible para editar.'),
      };

  Widget _buildForm(BuildContext context, EditPetFormReady state) {
    final cubit = context.read<EditPetCubit>();
    final verifying = state.status == EditPetStatus.verifying;
    final busy = verifying || state.status == EditPetStatus.saving;
    final needsVerification = state.status == EditPetStatus.verificationFailed;
    final message = switch (state.status) {
      EditPetStatus.failed =>
        'No pudimos actualizar el perro. Intenta de nuevo.',
      EditPetStatus.verificationFailed => 'No pudimos comprobar si se guardaron los cambios. Verifica el estado para continuar.',
      _ => null,
    };

    return ShelterDogForm(
      initialPet: state.pet,
      title: 'Editar perro',
      actionLabel: needsVerification ? 'Verificar cambios' : 'Actualizar',
      editable: !busy && !needsVerification,
      busy: busy,
      onBack: context.pop,
      onSubmit: cubit.submit,
      alternateAction: needsVerification ? cubit.retryVerification : null,
      footer: [
        const PetFormTitle('Foto de portada'),
        SizedBox(
          height: 160,
          child: ShelterPetCover(
            accountId: accountId,
            photo: state.pet.coverPhoto,
            semanticLabel: 'Foto de ${state.pet.name}',
          ),
        ),
        if (busy) ...[
          const LinearProgressIndicator(),
          Semantics(
            liveRegion: true,
            child: Text(verifying ? 'Verificando cambios…' : 'Actualizando…'),
          ),
        ],
        if (message != null)
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
