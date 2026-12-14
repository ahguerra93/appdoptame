import 'dart:async';
import 'dart:convert';

import 'package:appdoptame/config/supabase_config.dart';
import 'package:appdoptame/config/supabase_logging_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

final _projectUri = Uri.parse('https://app.example.test');

void main() {
  late List<String> logs;

  setUp(() => logs = []);

  test('response logging is opt-in', () {
    expect(
      const SupabaseConfig(url: '', publishableKey: '').logResponses,
      isFalse,
    );
  });

  test(
    'logs the inventory preview and limits both nested and outer rows',
    () async {
      final rows = List.generate(
        4,
        (shelter) => {
          'id': 'shelter-id-$shelter',
          'name': 'Shelter $shelter',
          'phone': 'private-phone',
          'pets': List.generate(
            4,
            (pet) => {
              'id': 'private-pet-id',
              'name': 'Pet $shelter/$pet',
              'age_group': 'puppy',
              'listing_status': 'draft',
              'description': 'private-description',
            },
          ),
        },
      );
      final client = _client(
        logs,
        (request) async => _jsonResponse(request, rows),
      );

      final response = await client.get(
        _projectUri.resolve(
          '/rest/v1/shelters?representative_id=private-account',
        ),
      );

      expect(response.bodyBytes, utf8.encode(jsonEncode(rows)));
      final log = logs.single;
      expect(log, contains('GET table shelters'));
      expect(log, matches(RegExp(r'\d+ ms')));
      expect(log, matches(RegExp(r'HTTP 200 · \d+ ms · 4 rows')));
      expect(log, contains('"name":"Shelter 0"'));
      expect(log, contains('"name":"Shelter 2"'));
      expect(log, contains('"name":"Pet 0/2"'));
      expect(log, contains('"age_group":"puppy"'));
      expect(log, contains('"listing_status":"draft"'));
      expect(log, contains('"pet_count":4'));
      for (final hidden in [
        'Shelter 3',
        'Pet 0/3',
        'shelter-id',
        'private',
        'representative_id',
      ]) {
        expect(log, isNot(contains(hidden)));
      }
    },
  );

  test('logs only the approved account access flags for the RPC', () async {
    final client = _client(
      logs,
      (request) async => _jsonResponse(request, {
        'is_admin': false,
        'can_manage_shelters': true,
        'access_token': 'secret-in-response',
        'details': {'can_manage_shelters': 'untrusted'},
      }),
    );

    await client.post(
      _projectUri.resolve('/rest/v1/rpc/current_account_access'),
      headers: {'Authorization': 'Bearer secret-in-header'},
      body: 'secret-in-request',
    );

    expect(logs.single, contains('POST rpc current_account_access'));
    expect(logs.single, contains('"can_manage_shelters":true'));
    expect(logs.single, contains('"is_admin":false'));
    expect(logs.single, isNot(contains('secret')));
    expect(logs.single, isNot(contains('untrusted')));
  });

  test(
    'limits body capture and summarizes unlisted and non-JSON resources',
    () async {
      final oversized = 'a' * (8 * 1024);
      final client = _client(logs, (request) async {
        return switch (request.url.pathSegments.last) {
          'shelters' => _jsonResponse(request, [
            {'name': oversized},
          ]),
          'profiles' => _jsonResponse(request, [
            {'name': 'private-name'},
          ]),
          _ => http.StreamedResponse(
            Stream.value(utf8.encode('private-text')),
            200,
            request: request,
            headers: {'content-type': 'text/plain'},
          ),
        };
      });

      await client.get(_projectUri.resolve('/rest/v1/shelters'));
      final unlisted = await client.send(
        http.Request('GET', _projectUri.resolve('/rest/v1/profiles')),
      );
      expect(unlisted, isNot(isA<http.BaseResponseWithUrl>()));
      await unlisted.stream.drain<void>();
      await client.get(_projectUri.resolve('/rest/v1/report'));

      expect(logs[0], contains('body exceeds 8 KiB'));
      expect(logs[0].length, lessThan(150));
      expect(logs[1], contains('JSON array (1 items)'));
      expect(logs[2], contains('non-JSON body'));
      expect(logs.join(), isNot(contains('private')));
    },
  );

  test('bypasses non-PostgREST traffic and other origins', () async {
    final responses = <http.StreamedResponse>[];
    final client = _client(logs, (request) async {
      final response = _jsonResponse(request, {'token': 'private'});
      responses.add(response);
      return response;
    });

    for (final url in [
      _projectUri.resolve('/auth/v1/token'),
      _projectUri.resolve('/storage/v1/object/file'),
      _projectUri.resolve('/functions/v1/notify'),
      _projectUri.resolve('/realtime/v1/connect'),
      Uri.parse('https://other.example.test/rest/v1/shelters'),
    ]) {
      final response = await client.send(http.Request('GET', url));
      expect(response, same(responses.last));
      await response.stream.drain<void>();
    }

    expect(logs, isEmpty);
  });

  test(
    'reports HTTP and network failure without logging exception text',
    () async {
      final failure = http.ClientException('private-network-detail');
      final client = _client(logs, (request) async {
        if (request.url.path.endsWith('offline')) throw failure;
        return _jsonResponse(request, {
          'code': 'PGRST116',
          'message': 'private-message',
          'details': 'private-details',
          'hint': 'private-hint',
        }, status: 406);
      });

      final response = await client.get(
        _projectUri.resolve('/rest/v1/shelters'),
      );
      expect(response.statusCode, 406);
      expect(jsonDecode(response.body)['message'], 'private-message');
      expect(
        logs.single,
        matches(RegExp(r'HTTP 406 · \d+ ms · error PGRST116')),
      );
      await expectLater(
        client.get(_projectUri.resolve('/rest/v1/offline')),
        throwsA(same(failure)),
      );
      expect(logs.last, contains('GET table offline'));
      expect(logs.last, contains('network failure'));
      expect(logs.join(), isNot(contains('private')));
    },
  );

  test(
    'suppresses body logging when a redirect changes the resource',
    () async {
      final bytes = utf8.encode('{"name":"external-private-data"}');
      final effectiveUri = Uri.parse(
        'https://other.example.test/rest/v1/shelters',
      );
      final client = _client(
        logs,
        (request) async => _ResponseWithUrl(
          Stream.value(bytes),
          request,
          effectiveUri,
          bytes.length,
        ),
      );

      final response = await client.get(
        _projectUri.resolve('/rest/v1/shelters'),
      );
      expect(response.bodyBytes, bytes);
      expect(logs.single, contains('redirected response'));
      expect(logs.single, isNot(contains('external-private-data')));
      expect(logs.single, isNot(contains('other.example.test')));
    },
  );

  test(
    'forwards each chunk immediately and preserves response metadata',
    () async {
      final controller = StreamController<List<int>>(sync: true);
      final first = utf8.encode('{"name":');
      final second = utf8.encode('"Shelter"}');
      final effectiveUri = _projectUri.resolve(
        '/rest/v1/shelters?redirected=true',
      );
      final request = http.Request(
        'GET',
        _projectUri.resolve('/rest/v1/shelters'),
      );
      final original = _ResponseWithUrl(
        controller.stream,
        request,
        effectiveUri,
        first.length + second.length,
      );
      final client = _client(logs, (_) async => original);

      final response = await client.send(request);
      final chunks = <List<int>>[];
      final receivedFirst = Completer<void>();
      final finished = Completer<void>();
      response.stream.listen((chunk) {
        chunks.add(chunk);
        if (chunks.length == 1) receivedFirst.complete();
      }, onDone: finished.complete);
      controller.add(first);
      await receivedFirst.future;
      expect(chunks, [first]);
      expect(logs, isEmpty);

      controller.add(second);
      await controller.close();
      await finished.future;
      expect(chunks, [first, second]);
      expect(logs.single, contains('"name":"Shelter"'));
      expect(response.request, same(request));
      expect(response.statusCode, original.statusCode);
      expect(response.headers, original.headers);
      expect(response.contentLength, original.contentLength);
      expect(response.isRedirect, original.isRedirect);
      expect(response.persistentConnection, original.persistentConnection);
      expect(response.reasonPhrase, original.reasonPhrase);
      expect((response as http.BaseResponseWithUrl).url, effectiveUri);
    },
  );

  test(
    'preserves stream errors and keeps logging failures out of requests',
    () async {
      final error = StateError('private-stream-error');
      final network = _client(
        logs,
        (request) async => http.StreamedResponse(
          Stream<List<int>>.error(error),
          200,
          request: request,
        ),
      );
      await expectLater(
        network.get(_projectUri.resolve('/rest/v1/shelters')),
        throwsA(same(error)),
      );
      expect(logs.single, contains('response stream failed'));
      expect(logs.single, isNot(contains('private')));

      final brokenSink = SupabaseLoggingClient(
        _Client((request) async => _jsonResponse(request, [])),
        supabaseUri: _projectUri,
        log: (_) => throw StateError('sink unavailable'),
      );
      addTearDown(brokenSink.close);
      final response = await brokenSink.get(
        _projectUri.resolve('/rest/v1/shelters'),
      );
      expect(response.body, '[]');
    },
  );
}

SupabaseLoggingClient _client(
  List<String> logs,
  Future<http.StreamedResponse> Function(http.BaseRequest) send,
) {
  final client = SupabaseLoggingClient(
    _Client(send),
    supabaseUri: _projectUri,
    log: logs.add,
  );
  addTearDown(client.close);
  return client;
}

http.StreamedResponse _jsonResponse(
  http.BaseRequest request,
  Object data, {
  int status = 200,
}) => http.StreamedResponse(
  Stream.value(utf8.encode(jsonEncode(data))),
  status,
  request: request,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

final class _Client extends http.BaseClient {
  _Client(this._send);

  final Future<http.StreamedResponse> Function(http.BaseRequest) _send;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      _send(request);
}

final class _ResponseWithUrl extends http.StreamedResponse
    implements http.BaseResponseWithUrl {
  _ResponseWithUrl(
    Stream<List<int>> stream,
    http.BaseRequest request,
    this.url,
    int length,
  ) : super(
        stream,
        201,
        request: request,
        headers: {'content-type': 'application/json', 'x-test': 'metadata'},
        contentLength: length,
        isRedirect: true,
        persistentConnection: false,
        reasonPhrase: 'Custom reason',
      );

  @override
  final Uri url;
}
