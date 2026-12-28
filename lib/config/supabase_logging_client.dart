import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

enum _ResourceKind { table, rpc }

typedef _Resource = ({_ResourceKind kind, String name});

/// Logs bounded, allowlisted previews for PostgREST responses.
final class SupabaseLoggingClient extends http.BaseClient {
  SupabaseLoggingClient(
    this._inner, {
    required this._supabaseUri,
    required this._log,
  });

  static const _byteLimit = 8 * 1024;
  static const _rowLimit = 3;
  static const _textLimit = 120;

  static final _resourceName = RegExp(r'^[A-Za-z_][A-Za-z0-9_.-]{0,62}$');
  static final _errorCode = RegExp(r'^(?:[A-Z0-9]{5}|PGRST[0-9]{3})$');
  static const _ageGroups = {'puppy', 'young', 'adult', 'senior'};
  static const _listingStatuses = {'draft', 'listed', 'archived', 'adopted'};

  final http.Client _inner;
  final Uri _supabaseUri;
  final void Function(String) _log;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final resource = _resourceFor(request.url);
    if (resource == null) return _inner.send(request);

    final label = '${request.method} ${resource.kind.name} ${resource.name}';
    final stopwatch = Stopwatch()..start();

    void report(String outcome, [String? summary]) {
      if (!stopwatch.isRunning) return;
      stopwatch.stop();
      try {
        final detail = summary == null ? '' : ' · $summary';
        _log(
          '[Supabase] $label · $outcome · ${stopwatch.elapsedMilliseconds} ms$detail',
        );
      } catch (_) {
        // A debug sink must not interfere with a response.
      }
    }

    final http.StreamedResponse response;
    try {
      response = await _inner.send(request);
    } catch (_) {
      report('network failure');
      rethrow;
    }

    final effectiveUri = response is http.BaseResponseWithUrl
        ? (response as http.BaseResponseWithUrl).url
        : null;
    final otherResource =
        effectiveUri != null && _resourceFor(effectiveUri) != resource;
    final type = response.headers['content-type']
        ?.split(';')
        .first
        .trim()
        .toLowerCase();
    final isJson =
        !otherResource &&
        (type == 'application/json' || (type?.endsWith('+json') ?? false));
    final bytes = BytesBuilder();
    var oversized = false;
    final stream = response.stream.transform(
      StreamTransformer<List<int>, List<int>>.fromHandlers(
        handleData: (chunk, sink) {
          if (isJson && !oversized) {
            if (bytes.length + chunk.length <= _byteLimit) {
              bytes.add(chunk);
            } else {
              oversized = true;
              bytes.clear();
            }
          }
          sink.add(chunk);
        },
        handleError: (error, stackTrace, sink) {
          report('HTTP ${response.statusCode}', 'response stream failed');
          sink.addError(error, stackTrace);
        },
        handleDone: (sink) {
          final summary = switch ((otherResource, oversized)) {
            (true, _) => 'redirected response',
            (_, true) => 'body exceeds 8 KiB',
            _ => _responseSummary(
              resource,
              response.statusCode,
              isJson,
              bytes.takeBytes(),
            ),
          };
          report('HTTP ${response.statusCode}', summary);
          sink.close();
        },
      ),
    );
    return effectiveUri == null
        ? _LoggedResponse(response, stream)
        : _LoggedResponseWithUrl(response, stream, effectiveUri);
  }

  @override
  void close() => _inner.close();

  _Resource? _resourceFor(Uri url) {
    if (url.scheme != _supabaseUri.scheme ||
        url.host != _supabaseUri.host ||
        url.port != _supabaseUri.port) {
      return null;
    }
    return switch (url.pathSegments) {
      ['rest', 'v1', final name]
          when name != 'rpc' && _resourceName.hasMatch(name) =>
        (kind: _ResourceKind.table, name: name),
      ['rest', 'v1', 'rpc', final name] when _resourceName.hasMatch(name) => (
        kind: _ResourceKind.rpc,
        name: name,
      ),
      _ => null,
    };
  }

  String _responseSummary(
    _Resource resource,
    int status,
    bool isJson,
    Uint8List bytes,
  ) {
    if (status == 204 || status == 304) return 'no body';
    if (!isJson) return 'non-JSON body';
    if (bytes.isEmpty) return 'empty body';

    final Object? data;
    try {
      data = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      return 'invalid JSON body';
    }

    if (status < 200 || status >= 300) {
      return switch (data) {
        {'code': final String code} when _errorCode.hasMatch(code) =>
          'error $code',
        _ => 'JSON error',
      };
    }

    final Map<String, Object?> Function(Map<String, dynamic>)? project =
        switch (resource) {
          (kind: _ResourceKind.table, name: 'shelters') => _shelterPreview,
          (kind: _ResourceKind.rpc, name: 'current_account_access') =>
            _accessPreview,
          _ => null,
        };

    return switch (data) {
      final List<dynamic> rows when project != null =>
        '${rows.length} rows · ${jsonEncode(_previewRows(rows, project))}',
      final List<dynamic> rows => 'JSON array (${rows.length} items)',
      final Map<String, dynamic> row when project != null => jsonEncode(
        project(row),
      ),
      Map<String, dynamic>() => 'JSON object',
      bool() => 'JSON boolean',
      num() => 'JSON number',
      String() => 'JSON string',
      _ => 'JSON null',
    };
  }

  static List<Map<String, Object?>> _previewRows(
    List<dynamic> rows,
    Map<String, Object?> Function(Map<String, dynamic>) project,
  ) => [
    for (final row in rows.take(_rowLimit))
      if (row is Map<String, dynamic>) project(row),
  ];

  static Map<String, Object?> _shelterPreview(Map<String, dynamic> row) {
    final pets = row['pets'];
    return {
      if (row['name'] case final String name) 'name': _boundedText(name),
      if (pets is List<dynamic>) ...{
        'pets': _previewRows(pets, _petPreview),
        if (pets.length > _rowLimit) 'pet_count': pets.length,
      },
    };
  }

  static Map<String, Object?> _petPreview(Map<String, dynamic> row) => {
    if (row['name'] case final String name) 'name': _boundedText(name),
    if (row['age_group'] case final String age when _ageGroups.contains(age))
      'age_group': age,
    if (row['listing_status'] case final String status
        when _listingStatuses.contains(status))
      'listing_status': status,
  };

  static Map<String, Object?> _accessPreview(Map<String, dynamic> row) => {
    if (row['can_manage_shelters'] case final bool canManageShelters)
      'can_manage_shelters': canManageShelters,
    if (row['is_admin'] case final bool isAdmin) 'is_admin': isAdmin,
  };

  static String _boundedText(String text) =>
      String.fromCharCodes(text.runes.take(_textLimit));
}

class _LoggedResponse extends http.StreamedResponse {
  _LoggedResponse(http.StreamedResponse original, Stream<List<int>> stream)
    : super(
        stream,
        original.statusCode,
        contentLength: original.contentLength,
        request: original.request,
        headers: original.headers,
        isRedirect: original.isRedirect,
        persistentConnection: original.persistentConnection,
        reasonPhrase: original.reasonPhrase,
      );
}

final class _LoggedResponseWithUrl extends _LoggedResponse
    implements http.BaseResponseWithUrl {
  _LoggedResponseWithUrl(super.original, super.stream, this.url);

  @override
  final Uri url;
}
