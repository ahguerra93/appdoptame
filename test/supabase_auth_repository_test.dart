import 'dart:convert';

import 'package:appdoptame/features/auth/data/supabase_auth_repository.dart';
import 'package:appdoptame/features/auth/domain/auth_repository.dart';
import 'package:appdoptame/features/auth/domain/auth_use_cases.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _id = 'new-adopter';
const _email = 'adopter@example.test';
const _user = {'id': _id, 'email': _email};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Google opens an external PKCE flow and waits for the code exchange',
    () async {
      final storage = _TestPkceStorage();
      final client = SupabaseClient(
        'https://project.example.test',
        'sb_publishable_test',
        authOptions: AuthClientOptions(
          autoRefreshToken: false,
          pkceAsyncStorage: storage,
        ),
        httpClient: MockClient((request) async {
          expect(request.url.path, '/auth/v1/token');
          expect(request.url.queryParameters['grant_type'], 'pkce');
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['auth_code'], 'test-code');
          expect(body['code_verifier'], isNotEmpty);
          return _jsonResponse({
            'access_token': 'test-session-token',
            'refresh_token': 'test-refresh-token',
            'token_type': 'bearer',
            'user': _user,
          });
        }),
      );
      addTearDown(client.dispose);

      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      var opened = false;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'launch');
        expect(call.arguments['useSafariVC'], isFalse);
        expect(call.arguments['useWebView'], isFalse);
        final url = Uri.parse(call.arguments['url'] as String);
        expect(url.host, 'project.example.test');
        expect(url.path, '/auth/v1/authorize');
        expect(url.queryParameters['provider'], 'google');
        expect(
          url.queryParameters['redirect_to'],
          'com.ahg.appdoptame://auth/callback',
        );
        expect(url.queryParameters['code_challenge_method'], 's256');
        expect(url.queryParameters['code_challenge'], isNotEmpty);
        return opened;
      });

      final repository = SupabaseAuthRepository(client);
      await expectLater(
        repository.signInWithGoogle(),
        throwsA(AuthFailure.unavailable),
      );
      opened = true;
      await repository.signInWithGoogle();
      expect(client.auth.currentSession, isNull);

      final account = repository.watchAccount().firstWhere(
        (account) => account != null,
      );
      await client.auth.getSessionFromUrl(
        Uri.parse('com.ahg.appdoptame://auth/callback?code=test-code'),
      );
      expect((await account)?.id, _id);
    },
  );

  test(
    'registers and uses the authenticated ID for duplicate-safe profile setup',
    () async {
      var profileWrites = 0;
      final repository = _repository((request) async {
        expect(request.method, 'POST');
        switch (request.url.path) {
          case '/auth/v1/signup':
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body['email'], _email);
            expect(body['password'], '  password  ');
            return _jsonResponse({
              'access_token': 'test-session-token',
              'refresh_token': 'test-refresh-token',
              'token_type': 'bearer',
              'user': _user,
            });
          case '/rest/v1/profiles':
            profileWrites++;
            expect(
              request.headers['authorization'],
              'Bearer test-session-token',
            );
            expect(
              request.headers['prefer'],
              contains('resolution=ignore-duplicates'),
            );
            expect(request.url.queryParameters['on_conflict'], 'id');
            expect(jsonDecode(request.body), {'id': _id});
            return http.Response('', 201);
          case '/rest/v1/rpc/current_account_access':
            return _jsonResponse({
              'can_manage_shelters': false,
              'incomplete_shelter_id': 'pending-shelter',
              'is_admin': false,
            });
          default:
            fail('Unexpected request to ${request.url.path}');
        }
      });

      expect(
        await SignUp(repository)(
          email: '  $_email  ',
          password: '  password  ',
        ),
        SignUpOutcome.sessionStarted,
      );
      await expectLater(
        repository.ensureProfile('another-account'),
        throwsA(AuthFailure.unavailable),
      );
      await repository.ensureProfile(_id);
      await repository.ensureProfile(_id);
      expect(profileWrites, 2);
      final access = await repository.loadAccountAccess();
      expect(access.permissions, isEmpty);
      expect(access.incompleteShelterId, 'pending-shelter');
      expect(access.hasShelterRegistration, isTrue);
    },
  );

  test(
    'a sign-up response without a session requires email confirmation',
    () async {
      final repository = _repository((request) async {
        expect(request.url.path, '/auth/v1/signup');
        return _jsonResponse(_user);
      });

      expect(
        await repository.signUp(email: _email, password: 'test password'),
        SignUpOutcome.emailConfirmationRequired,
      );
      await expectLater(
        repository.ensureProfile(_id),
        throwsA(AuthFailure.unavailable),
      );
    },
  );
}

SupabaseAuthRepository _repository(MockClientHandler handler) {
  final client = SupabaseClient(
    'https://project.example.test',
    'sb_publishable_test',
    authOptions: const AuthClientOptions(
      autoRefreshToken: false,
      authFlowType: AuthFlowType.implicit,
    ),
    httpClient: MockClient((request) async {
      final response = await handler(request);
      return http.Response.bytes(
        response.bodyBytes,
        response.statusCode,
        headers: response.headers,
        request: request,
      );
    }),
  );
  addTearDown(client.dispose);
  return SupabaseAuthRepository(client);
}

http.Response _jsonResponse(Map<String, Object> body) => http.Response(
  jsonEncode(body),
  200,
  headers: {'content-type': 'application/json'},
);

final class _TestPkceStorage implements GotrueAsyncStorage {
  final _items = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _items[key];

  @override
  Future<void> setItem({required String key, required String value}) async {
    _items[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    _items.remove(key);
  }
}
