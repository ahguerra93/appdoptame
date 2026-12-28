/// A short-lived cover returned alongside an adoption request.
({Uri? url, DateTime? expiresAt}) adoptionRequestPhoto(Object? pet) {
  if (pet is! Map || pet['cover_photo'] == null) {
    return (url: null, expiresAt: null);
  }
  final photo = pet['cover_photo'];
  if (photo is! Map ||
      photo['url'] is! String ||
      photo['expires_at'] is! String) {
    throw const FormatException('Invalid adoption request photo');
  }
  final url = Uri.parse(photo['url'] as String);
  if (url.scheme != 'https' || url.host.isEmpty) {
    throw const FormatException('Invalid adoption request photo URL');
  }
  return (
    url: url,
    expiresAt: DateTime.parse(photo['expires_at'] as String).toUtc(),
  );
}
