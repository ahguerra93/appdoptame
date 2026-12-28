import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/account_signed_image.dart';
import '../../../common/widgets/onboarding_step_screen.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/pet_submission.dart';
import '../domain/shelter_registration_readiness.dart';
import 'cubit/shelter_data_cubit.dart';
import 'pet_photo_picker.dart';
import 'shelter_photo_picker_button.dart';
import 'shelter_photo_strip.dart';
import 'shelter_approval_screen.dart';

class ShelterPhotosScreen extends StatelessWidget {
  const ShelterPhotosScreen({super.key, this.shelterId});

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
      create: (_) =>
          getIt<ShelterDataCubit>(param1: accountId, param2: shelterId)..load(),
      child: _ShelterPhotosPage(
        accountId: accountId,
        picker: getIt<PetPhotoPicker>(),
      ),
    );
  }
}

class _ShelterPhotosPage extends StatefulWidget {
  const _ShelterPhotosPage({required this.accountId, required this.picker});
  final String accountId;
  final PetPhotoPicker picker;
  @override
  State<_ShelterPhotosPage> createState() => _ShelterPhotosPageState();
}

class _ShelterPhotosPageState extends State<_ShelterPhotosPage> {
  bool _picking = false;
  String? _pickerError;
  ShelterDataState get state => context.read<ShelterDataCubit>().state;
  ShelterDataCubit get _cubit => context.read<ShelterDataCubit>();
  bool get _rejected =>
      state.registration?.status == ShelterRegistrationStatus.rejected;
  bool get _editable =>
      !_rejected &&
      !_picking &&
      !state.busy &&
      !state.retrying &&
      state.registration != null;
  Future<void> _pickPhotos() async {
    if (!_editable || state.remainingPhotos == 0) return;
    final source = await showShelterPhotoSources(context);
    if (!mounted || source == null || !_editable) return;
    final cubit = _cubit;
    final remaining = state.remainingPhotos;
    if (remaining == 0) return;
    setState(() {
      _picking = true;
      _pickerError = null;
    });
    try {
      final photos = await widget.picker.pick(source, remaining);
      if (!mounted) return;
      if (photos.any(
        (photo) => photo.jpeg.isEmpty || photo.jpeg.length > PetPhoto.maxBytes,
      )) {
        throw const FormatException('Invalid compressed photo');
      }
      cubit.addPhotos(photos);
    } on FormatException {
      if (mounted) {
        setState(
          () => _pickerError = 'Elige una imagen válida de hasta 10 MB.',
        );
      }
    } on Exception {
      if (mounted) {
        setState(
          () => _pickerError = 'No pudimos abrir las fotos. Intenta de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  List<ShelterPhotoPreview> _previews() {
    final canRemove =
        !_picking &&
        !state.busy &&
        state.status != ShelterDataStatus.removalFailed;
    final occupied = state.photos.map((photo) => photo.position).toSet();
    final positions = [
      for (var position = 0; position < PetPhoto.maxCount; position++)
        if (!occupied.contains(position)) position,
    ];
    final visibleSelections = state.selected.where(
      (photo) => !state.photos.any(
        (saved) =>
            saved.objectKey == '${state.registration?.id}/${photo.id}.jpg',
      ),
    );
    final previews = <({int position, ShelterPhotoPreview preview})>[
      for (final photo in state.photos)
        (
          position: photo.position,
          preview: (
            key: photo.objectKey,
            image: photo.previewUrl == null
                ? null
                : AccountSignedImage(
                    photo.previewUrl!,
                    accountId: widget.accountId,
                  ),
            onRemove: canRemove && !_rejected
                ? () => _cubit.removeSaved(photo)
                : null,
          ),
        ),
      for (final (index, photo) in visibleSelections.indexed)
        (
          position: index < positions.length
              ? positions[index]
              : PetPhoto.maxCount + index,
          preview: (
            key: photo.id,
            image: ResizeImage.resizeIfNeeded(
              288,
              null,
              MemoryImage(photo.jpeg),
            ),
            onRemove: canRemove ? () => _cubit.removeSelected(photo) : null,
          ),
        ),
    ]..sort((a, b) => a.position.compareTo(b.position));
    return [for (final item in previews) item.preview];
  }

  void _onState(BuildContext context, ShelterDataState state) {
    final session = context.read<SessionCubit>().state;
    if (state.status == ShelterDataStatus.saved &&
        session is SessionSignedIn &&
        !session.signingOut &&
        session.account.id == widget.accountId &&
        ModalRoute.isCurrentOf(context) == true) {
      final shelterId = state.registration?.id;
      context.goNamed(
        state.registrationComplete
            ? AppRoutes.shelterApprovalName
            : AppRoutes.shelterOverviewName,
        extra: state.registrationComplete
            ? ShelterApprovalOrigin.registrationCompleted
            : null,
        queryParameters: {AppRoutes.shelterRegistrationId: ?shelterId},
      );
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<ShelterDataCubit, ShelterDataState>(
    listener: _onState,
    builder: (context, state) => PopScope(
      canPop: !state.busy && !_picking,
      child: OnboardingStepScreen(
        title: 'Fotos del refugio',
        description: 'Agrega fotos de tu refugio.',
        canGoBack: !state.busy && !_picking,
        children: [
          if (state.status == ShelterDataStatus.loading)
            const Center(child: CircularProgressIndicator())
          else if (state.status == ShelterDataStatus.loadFailed) ...[
            const Text('No pudimos cargar las fotos del refugio.'),
            OutlinedButton(
              onPressed: _cubit.load,
              child: const Text('Reintentar'),
            ),
          ] else if (state.registration == null) ...[
            const Text('Completa primero los datos del refugio.'),
            FilledButton(
              onPressed: () => context.goNamed(AppRoutes.shelterOverviewName),
              child: const Text('Volver al registro'),
            ),
          ] else ...[
            if (state.photosCompleted != true)
              const Text(
                'Guarda al menos una foto del refugio para completar el registro.',
              ),
            ShelterPhotoStrip(photos: _previews()),
            if (!_rejected)
              ShelterPhotoPickerButton(
                picking: _picking,
                onPressed: _editable && state.remainingPhotos > 0
                    ? _pickPhotos
                    : null,
              ),
            if (_pickerError case final message?)
              Text(
                message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (state.busy) const LinearProgressIndicator(),
            if (state.retrying)
              Text(switch (state.status) {
                ShelterDataStatus.photoLimitReached => 'El refugio admite hasta cinco fotos. Quita una foto para continuar.',
                ShelterDataStatus.removalFailed =>
                  'No pudimos terminar de quitar la foto. Intenta de nuevo.',
                _ => 'No pudimos confirmar que se guardaron todas las fotos. Reintenta para continuar.',
              }),
            if (!_rejected)
              FilledButton(
                onPressed: state.busy || _picking
                    ? null
                    : state.retrying
                    ? _cubit.retry
                    : (state.photosCompleted == true ||
                          state.selected.isNotEmpty)
                    ? _cubit.submitPhotos
                    : null,
                child: Text(state.retrying ? 'Reintentar' : 'Continuar'),
              ),
          ],
        ],
      ),
    ),
  );
}
