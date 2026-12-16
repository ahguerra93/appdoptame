import 'package:flutter/foundation.dart';

/// Log only diagnostic fields produced by the app. Exceptions from Storage
/// and image providers can contain signed URLs.
void logAdminImageEvent(String event, {Object? error}) {
  if (kDebugMode) {
    final errorType = error == null ? '' : ' errorType=${error.runtimeType}';
    debugPrint('[admin-images] $event$errorType');
  }
}
