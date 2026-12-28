final class SupabaseConfig {
  const SupabaseConfig({
    required this.url,
    required this.publishableKey,
    this.logResponses = false,
  });

  static const environment = SupabaseConfig(
    url: String.fromEnvironment('SUPABASE_URL'),
    publishableKey: String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
    logResponses: bool.fromEnvironment('SUPABASE_LOG_RESPONSES'),
  );

  final String url;
  final String publishableKey;
  final bool logResponses;

  bool get isValid {
    final uri = Uri.tryParse(url);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        (uri.path.isEmpty || uri.path == '/') &&
        RegExp(r'^sb_publishable_[A-Za-z0-9_-]+$').hasMatch(publishableKey);
  }
}
