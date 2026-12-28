import 'package:flutter/material.dart';

import '../../../common/app_dimens.dart';
import '../../../common/widgets/account_signed_image.dart';
import '../admin_image_diagnostics.dart';
import '../domain/admin_shelter_request.dart';

class AdminShelterPhotoBanner extends StatefulWidget {
  const AdminShelterPhotoBanner({
    required this.accountId,
    required this.shelterName,
    required this.photos,
    required this.loadFailed,
    required this.onRetry,
    super.key,
  });

  final String accountId;
  final String shelterName;
  final List<AdminShelterPhoto>? photos;
  final bool loadFailed;
  final VoidCallback? onRetry;

  @override
  State<AdminShelterPhotoBanner> createState() =>
      _AdminShelterPhotoBannerState();
}

class _AdminShelterPhotoBannerState extends State<AdminShelterPhotoBanner> {
  int _page = 0;

  @override
  void didUpdateWidget(covariant AdminShelterPhotoBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.photos == null) _page = 0;
  }

  void _onPageChanged(int page) => setState(() => _page = page);

  Widget _placeholder({required String message, VoidCallback? onRetry}) =>
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppDimens.space8,
          children: [
            const Icon(Icons.home_work_outlined, size: 32),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: const Text('Reintentar fotos'),
              ),
          ],
        ),
      );

  Widget _unavailablePhoto() => _placeholder(
    message: 'No pudimos cargar la foto.',
    onRetry: widget.onRetry,
  );

  Widget _photo(AdminShelterPhoto photo, int index, String label) {
    final url = photo.url;
    if (url == null) return _unavailablePhoto();
    if (!photo.expiresAt.isAfter(DateTime.now())) {
      logAdminImageEvent('shelter photo=${index + 1} signed URL expired');
      return _unavailablePhoto();
    }
    return Image(
      image: AccountSignedImage(url, accountId: widget.accountId),
      fit: BoxFit.cover,
      semanticLabel: label,
      errorBuilder: (_, error, _) {
        final status = error is NetworkImageLoadException
            ? ' http=${error.statusCode}'
            : '';
        logAdminImageEvent(
          'shelter photo=${index + 1} load failed$status',
          error: error,
        );
        return _unavailablePhoto();
      },
    );
  }

  Widget _gallery(List<AdminShelterPhoto> photos) {
    if (photos.length == 1) {
      return _photo(photos.single, 0, 'Foto de ${widget.shelterName}');
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          allowImplicitScrolling: true,
          itemCount: photos.length,
          onPageChanged: _onPageChanged,
          itemBuilder: (_, index) => _photo(
            photos[index],
            index,
            'Foto ${index + 1} de ${photos.length} de ${widget.shelterName}',
          ),
        ),
        PositionedDirectional(
          start: AppDimens.space16,
          bottom: AppDimens.space8,
          child: Chip(
            label: Text(
              '${_page.clamp(0, photos.length - 1) + 1} / ${photos.length}',
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.radius16),
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 176),
          child: AspectRatio(
            aspectRatio: 2,
            child: switch (photos) {
              null => const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Cargando fotos del refugio',
                ),
              ),
              [] when widget.loadFailed => _placeholder(
                message: 'No pudimos cargar las fotos del refugio.',
                onRetry: widget.onRetry,
              ),
              [] => _placeholder(message: 'Sin fotos del refugio'),
              _ => _gallery(photos),
            },
          ),
        ),
      ),
    );
  }
}
