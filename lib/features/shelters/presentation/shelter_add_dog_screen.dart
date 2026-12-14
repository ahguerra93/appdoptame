import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../di/di.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/create_pet_use_case.dart';
import '../domain/pet_submission.dart';
import 'cubit/add_pet_cubit.dart';
import 'pet_photo_picker.dart';
import 'shelter_dog_form.dart';

class ShelterAddDogScreen extends StatelessWidget {
  const ShelterAddDogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SessionCubit>().state;
    if (state is! SessionSignedIn ||
        state.access?.allows(AccountPermission.manageShelters) != true) {
      return const SizedBox.shrink();
    }

    final representativeId = state.account.id;
    return BlocProvider(
      key: ValueKey(representativeId),
      create: (_) => getIt<AddPetCubit>(param1: representativeId),
      child: _AddDogForm(picker: getIt<PetPhotoPicker>()),
    );
  }
}

class _AddDogForm extends StatefulWidget {
  const _AddDogForm({required this.picker});

  final PetPhotoPicker picker;

  @override
  State<_AddDogForm> createState() => _AddDogFormState();
}

class _AddDogFormState extends State<_AddDogForm> {
  final _photos = <PetPhoto>[];
  String? _photoError;
  bool _picking = false;

  Future<void> _pickPhotos() async {
    if (_picking || _photos.length >= PetPhoto.maxCount) return;
    final source = await showModalBottomSheet<PetPhotoSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tomar foto'),
              onTap: () => Navigator.pop(context, PetPhotoSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(context, PetPhotoSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted || _picking) return;

    setState(() => _picking = true);
    try {
      final photos = await widget.picker.pick(
        source,
        PetPhoto.maxCount - _photos.length,
      );
      if (!mounted || photos.isEmpty) return;
      if (photos.any(
        (photo) => photo.jpeg.isEmpty || photo.jpeg.length > PetPhoto.maxBytes,
      )) {
        throw const FormatException('Invalid compressed photo');
      }
      setState(() {
        _photos.addAll(photos.take(PetPhoto.maxCount - _photos.length));
        _photoError = null;
      });
    } on FormatException {
      if (mounted) {
        setState(() {
          _photoError = 'Elige una imagen válida de hasta 10 MB.';
        });
      }
    } on Exception {
      if (mounted) {
        setState(
          () => _photoError = 'No pudimos abrir las fotos. Intenta de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  bool _validatePhotos() {
    if (_photos.isNotEmpty) return true;
    setState(() => _photoError = 'Agrega al menos una foto.');
    return false;
  }

  void _submit(PetDetails details) {
    final cubit = context.read<AddPetCubit>();
    if (_picking || cubit.state is AddPetSaving) return;
    cubit.submit(details, _photos);
  }

  void _close() {
    if (context.read<AddPetCubit>().state is! AddPetSaving) context.pop();
  }

  Future<void> _onStateChanged(BuildContext context, AddPetState state) async {
    if (state is! AddPetPublished) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return;

    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    // The shared messenger can place a snackbar on both scaffolds during pop.
    await route.completed;
    if (messenger.mounted) {
      messenger.showSnackBar(const SnackBar(content: Text('Perro publicado.')));
    }
  }

  void _removePhoto(PetPhoto photo) {
    setState(() {
      _photos.remove(photo);
      _photoError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddPetCubit, AddPetState>(
      listener: _onStateChanged,
      builder: (context, state) {
        final saving = state is AddPetSaving;
        final error = state is AddPetFailed ? state.error : null;
        final retry = error == AddPetError.resumeDraft;
        final unknownDraft = error == AddPetError.unknownDraft;
        final editable = !saving && !retry && !unknownDraft && !_picking;
        final scheme = Theme.of(context).colorScheme;

        return ShelterDogForm(
          title: 'Agregar perro',
          actionLabel: switch (error) {
            AddPetError.unknownDraft => 'Volver al inventario',
            AddPetError.resumeDraft => 'Reintentar',
            _ => 'Guardar',
          },
          alternateAction: switch (error) {
            AddPetError.unknownDraft => _close,
            AddPetError.resumeDraft => context.read<AddPetCubit>().retry,
            _ => null,
          },
          editable: editable,
          busy: saving,
          onBack: _close,
          onSubmit: _submit,
          validateFooter: _validatePhotos,
          footer: [
            if (_photos.isNotEmpty)
              Wrap(
                spacing: AppDimens.space8,
                runSpacing: AppDimens.space8,
                children: [
                  for (final (index, photo) in _photos.indexed)
                    _PhotoPreview(
                      key: ValueKey(photo.id),
                      photo: photo,
                      index: index,
                      onRemove: editable ? () => _removePhoto(photo) : null,
                    ),
                ],
              ),
            OutlinedButton.icon(
              onPressed: editable && _photos.length < PetPhoto.maxCount
                  ? _pickPhotos
                  : null,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 64),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radius16),
                ),
              ),
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(_picking ? 'Preparando fotos…' : 'Subir foto'),
            ),
            if (_photoError case final message?)
              Text(message, style: TextStyle(color: scheme.error)),
            if (saving) ...[
              const LinearProgressIndicator(),
              Semantics(
                liveRegion: true,
                child: Text(_stageLabel(state.stage)),
              ),
            ],
            if (error != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  _errorLabel(error),
                  style: TextStyle(color: scheme.error),
                ),
              ),
          ],
        );
      },
    );
  }

  String _stageLabel(PetCreationStage stage) => switch (stage) {
    PetCreationStage.creatingDraft => 'Creando borrador…',
    PetCreationStage.attachingPhotos => 'Guardando fotos…',
    PetCreationStage.publishing => 'Publicando…',
  };

  String _errorLabel(AddPetError error) => switch (error) {
    AddPetError.unavailableShelter => 'Tu cuenta no tiene un refugio aprobado.',
    AddPetError.draftRejected =>
      'No pudimos guardar el perro. Intenta de nuevo.',
    AddPetError.unknownDraft => 'No pudimos confirmar si se guardó el perro. Revisa el inventario antes de agregarlo de nuevo.',
    AddPetError.resumeDraft => 'No pudimos confirmar la publicación. Reintenta para completar el proceso.',
  };
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({
    super.key,
    required this.photo,
    required this.index,
    required this.onRemove,
  });

  final PetPhoto photo;
  final int index;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radius8),
                child: Image.memory(
                  photo.jpeg,
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                  cacheWidth: 288,
                  semanticLabel: 'Foto ${index + 1}',
                ),
              ),
              if (onRemove != null)
                IconButton.filledTonal(
                  icon: const Icon(Icons.close),
                  tooltip: 'Quitar foto ${index + 1}',
                  onPressed: onRemove,
                ),
            ],
          ),
          if (index == 0) const Text('Portada'),
        ],
      ),
    );
  }
}
