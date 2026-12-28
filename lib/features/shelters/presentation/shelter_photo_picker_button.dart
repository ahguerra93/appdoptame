import 'package:flutter/material.dart';

import '../../../common/app_dimens.dart';
import 'pet_photo_picker.dart';

class ShelterPhotoPickerButton extends StatelessWidget {
  const ShelterPhotoPickerButton({
    super.key,
    required this.picking,
    required this.onPressed,
  });

  final bool picking;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 64),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radius16),
      ),
    ),
    icon: const Icon(Icons.add_a_photo_outlined),
    label: Text(picking ? 'Preparando fotos…' : 'Subir foto'),
  );
}

Future<PetPhotoSource?> showShelterPhotoSources(BuildContext context) =>
    showModalBottomSheet<PetPhotoSource>(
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
