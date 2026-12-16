import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/load_shelter_cover.dart';

enum ShelterListScope { catalog, current, past, own }

final class ListSheltersFunction {
  const ListSheltersFunction(this._client);

  final SupabaseClient _client;

  Future<({List<Map<String, dynamic>> shelters, bool hasMore})> load({
    required ShelterListScope scope,
    required int page,
    required int pageSize,
    String? shelterId,
  }) async {
    final response = await _client.functions.invoke(
      'list-shelters',
      body: {
        'scope': scope.name,
        'page': page,
        'page_size': pageSize,
        'shelter_id': ?shelterId,
      },
    );
    if (response.data
        case {
          'shelters': final List<Object?> shelters,
          'page': final int returnedPage,
          'page_size': final int returnedSize,
          'has_more': final bool hasMore,
        }
        when returnedPage == page &&
            returnedSize == pageSize &&
            shelters.length <= pageSize &&
            (!hasMore || shelters.length == pageSize)) {
      return (
        shelters: [
          for (final row in shelters)
            if (row is Map<String, dynamic>)
              row
            else
              throw const FormatException('Invalid shelter row'),
        ],
        hasMore: hasMore,
      );
    }
    throw const FormatException('Invalid shelter page');
  }
}

ShelterCover? shelterCoverFromResponse(Object? photos) {
  if (photos case final List<Object?> entries) {
    if (entries.firstOrNull case {
      'url': final String url,
      'expires_at': final String expiresAt,
    }) {
      final uri = Uri.tryParse(url);
      final expiry = DateTime.tryParse(expiresAt);
      if (uri != null &&
          (uri.scheme == 'https' || uri.scheme == 'http') &&
          uri.host.isNotEmpty &&
          expiry != null) {
        return ShelterCover(url: uri, expiresAt: expiry);
      }
    }
  }
  return null;
}
