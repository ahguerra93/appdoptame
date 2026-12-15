const supabaseAuthRedirect = 'com.ahg.appdoptame://auth/callback';

bool isSupabaseAuthCallback(Uri uri) {
  if (uri.scheme != 'com.ahg.appdoptame' ||
      uri.authority != 'auth' ||
      uri.path != '/callback') {
    return false;
  }

  try {
    final query = uri.queryParametersAll;
    final fragment = Uri.splitQueryString(uri.fragment);
    // The SDK also accepts implicit-flow tokens. This app only uses PKCE.
    const tokenKeys = {'access_token', 'refresh_token'};
    if (tokenKeys.any(
      (key) => query.containsKey(key) || fragment.containsKey(key),
    )) {
      return false;
    }

    const errorKeys = {'error', 'error_code', 'error_description'};
    if (errorKeys.any(
      (key) => query.containsKey(key) || fragment.containsKey(key),
    )) {
      return true;
    }

    final codes = query['code'];
    return !uri.hasFragment &&
        codes != null &&
        codes.length == 1 &&
        codes.single.isNotEmpty;
  } on FormatException {
    return false;
  }
}
