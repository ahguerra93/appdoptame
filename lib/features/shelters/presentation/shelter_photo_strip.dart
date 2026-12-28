import 'package:flutter/material.dart';

import '../../../common/app_dimens.dart';

typedef ShelterPhotoPreview = ({
  String key,
  ImageProvider<Object>? image,
  VoidCallback? onRemove,
});

class ShelterPhotoStrip extends StatelessWidget {
  const ShelterPhotoStrip({super.key, required this.photos});

  final List<ShelterPhotoPreview> photos;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppDimens.space8,
    runSpacing: AppDimens.space8,
    children: [
      for (final (index, photo) in photos.indexed)
        _PhotoPreview(key: ValueKey(photo.key), photo: photo, index: index),
    ],
  );
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({super.key, required this.photo, required this.index});

  final ShelterPhotoPreview photo;
  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.image_outlined)),
    );
    final image = photo.image;
    return SizedBox(
      width: 96,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radius8),
                child: SizedBox.square(
                  dimension: 96,
                  child: image == null
                      ? placeholder
                      : Image(
                          image: image,
                          fit: BoxFit.cover,
                          semanticLabel: 'Foto ${index + 1}',
                          errorBuilder: (_, _, _) => placeholder,
                        ),
                ),
              ),
              if (photo.onRemove != null)
                IconButton.filledTonal(
                  icon: const Icon(Icons.close),
                  tooltip: 'Quitar foto ${index + 1}',
                  onPressed: photo.onRemove,
                ),
            ],
          ),
          if (index == 0) const Text('Portada'),
        ],
      ),
    );
  }
}
