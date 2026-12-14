import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Includes the account in Flutter's memory cache key for a signed cover URL.
final class ShelterCoverImage extends ImageProvider<ShelterCoverImage> {
  ShelterCoverImage(Uri url, {required this._accountId})
    : _image = NetworkImage(url.toString());

  final String _accountId;
  final NetworkImage _image;

  @override
  Future<ShelterCoverImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    ShelterCoverImage key,
    ImageDecoderCallback decode,
  ) {
    final completer = key._image.loadImage(key._image, decode);
    completer.addEphemeralErrorListener((_, _) {
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
    });
    return completer;
  }

  @override
  bool operator ==(Object other) =>
      other is ShelterCoverImage &&
      other._accountId == _accountId &&
      other._image == _image;

  @override
  int get hashCode => Object.hash(_accountId, _image);
}
