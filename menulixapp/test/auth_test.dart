import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:menulixapp/localizations/app_strings.dart';
import 'package:menulixapp/models/login_request_model.dart';
import 'package:menulixapp/services/api_config.dart';
import 'package:menulixapp/services/api_service.dart';
import 'package:menulixapp/services/auth_repository.dart';
import 'package:menulixapp/services/cookie_store.dart';
import 'package:menulixapp/view_models/login_viewmodel.dart';
import 'package:menulixapp/view_models/session_viewmodel.dart';

class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> data = <String, String>{};

  @override
  Future<void> delete(String key) async => data.remove(key);

  @override
  Future<String?> read(String key) async => data[key];

  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Get.testMode = true;

  const baseUrl = 'https://menulix.netlify.app';
  const sessionCookieHeader =
      'admin_session=signed.token; Path=/; Max-Age=3600; Secure; HttpOnly; SameSite=lax';

  tearDown(() {
    Get.reset();
  });

  group('ApiConfig', () {
    test('enforces HTTPS for non-local hosts', () {
      expect(
        () => ApiConfig(baseUrl: 'http://menulix.netlify.app'),
        throwsArgumentError,
      );
      expect(
        ApiConfig(baseUrl: 'https://menulix.netlify.app/').baseUrl,
        baseUrl,
      );
      expect(
        ApiConfig(baseUrl: 'http://localhost:3000').baseUrl,
        'http://localhost:3000',
      );
    });
  });

  group('CookieStore persistence & expiration', () {
    test('captures cookie, persists across instances, and expires properly',
        () async {
      final storage = InMemoryKeyValueStore();
      var now = DateTime.utc(2026, 12, 28, 10, 0, 0);
      final uri = Uri.parse('$baseUrl/api/admin/login');

      final store1 = CookieStore(storage: storage, clock: () => now);
      await store1.saveFromSetCookieHeader(uri, sessionCookieHeader);
      expect(await store1.hasCookie(uri, 'admin_session'), isTrue);

      // Simulate app restart with a fresh CookieStore reading the same storage.
      final store2 = CookieStore(storage: storage, clock: () => now);
      expect(
        await store2.buildCookieHeader(Uri.parse('$baseUrl/api/admin/check-session')),
        'admin_session=signed.token',
      );

      // Advance past 1-hour Max-Age -> cookie must be treated as expired.
      now = now.add(const Duration(seconds: 3601));
      expect(await store2.hasCookie(uri, 'admin_session'), isFalse);
      expect(
        await store2.buildCookieHeader(Uri.parse('$baseUrl/api/admin/check-session')),
        isNull,
      );
    });

    test('splits comma-containing Expires dates without breaking cookie', () {
      const header =
          'admin_session=abc; Path=/; Expires=Mon, 28 Dec 2026 11:00:00 GMT; Secure; HttpOnly';
      final parts = CookieStore.splitSetCookieHeader(header);
      expect(parts.length, 1);
      expect(parts.first, contains('Expires=Mon, 28 Dec 2026 11:00:00 GMT'));
    });

    test('deletes cookie when backend sends Max-Age=0', () async {
      final storage = InMemoryKeyValueStore();
      final uri = Uri.parse('$baseUrl/api/admin/logout');
      final store = CookieStore(storage: storage);

      await store.saveFromSetCookieHeader(uri, sessionCookieHeader);
      expect(await store.hasCookie(uri, 'admin_session'), isTrue);

      await store.saveFromSetCookieHeader(
        uri,
        'admin_session=; Path=/; Max-Age=0; Secure; HttpOnly; SameSite=lax',
      );
      expect(await store.hasCookie(uri, 'admin_session'), isFalse);
    });
  });

  group('AuthRepository & ApiService', () {
    ApiService buildService({
      required http.Client client,
      required InMemoryKeyValueStore storage,
    }) {
      return ApiService(
        config: ApiConfig(baseUrl: baseUrl),
        cookieStore: CookieStore(storage: storage),
        client: client,
      );
    }

    test('1. successful login captures cookie and verifies session', () async {
      final storage = InMemoryKeyValueStore();
      String? attachedCookieOnCheck;

      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/admin/login') {
          return http.Response(
            jsonEncode({
              'ok': true,
              'restaurantId': 'rest_1',
              'restaurantSlug': 'sample-bistro',
              'adminUserId': 'admin_1',
            }),
            200,
            headers: {'set-cookie': sessionCookieHeader},
          );
        }
        if (request.url.path == '/api/admin/check-session') {
          attachedCookieOnCheck = request.headers['cookie'];
          return http.Response(
            jsonEncode({
              'authenticated': true,
              'restaurantId': 'rest_1',
              'restaurantSlug': 'sample-bistro',
              'adminUserId': 'admin_1',
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final repo = AuthRepositoryImpl(
        buildService(client: mockClient, storage: storage),
      );
      final login = await repo.login(
        const LoginRequestModel(slug: 'sample-bistro', pin: '1234'),
      );
      expect(login.ok, isTrue);
      expect(login.restaurantSlug, 'sample-bistro');

      final session = await repo.checkSession();
      expect(attachedCookieOnCheck, 'admin_session=signed.token');
      expect(session?.restaurantId, 'rest_1');
      expect(session?.restaurantSlug, 'sample-bistro');
    });

    test('rejects login JSON when Set-Cookie header is missing', () async {
      final storage = InMemoryKeyValueStore();
      final mockClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'ok': true,
            'restaurantId': 'rest_1',
            'restaurantSlug': 'sample-bistro',
            'adminUserId': 'admin_1',
          }),
          200,
        );
      });

      final repo = AuthRepositoryImpl(
        buildService(client: mockClient, storage: storage),
      );

      await expectLater(
        () => repo.login(
          const LoginRequestModel(slug: 'sample-bistro', pin: '1234'),
        ),
        throwsA(isA<ApiException>()),
      );
    });

    test('2. invalid PIN returns 401 friendly error', () async {
      final storage = InMemoryKeyValueStore();
      final mockClient = MockClient((_) async {
        return http.Response(
          jsonEncode({'error': 'Invalid PIN or restaurant'}),
          401,
        );
      });

      final repo = AuthRepositoryImpl(
        buildService(client: mockClient, storage: storage),
      );
      await expectLater(
        () => repo.login(
          const LoginRequestModel(slug: 'sample-bistro', pin: '0000'),
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.message, 'message', AppStrings.invalidPinError),
        ),
      );
    });

    test('4. invalid JSON response body throws ApiException', () async {
      final storage = InMemoryKeyValueStore();
      final mockClient = MockClient((_) async {
        return http.Response('not-valid-json', 200);
      });

      final repo = AuthRepositoryImpl(
        buildService(client: mockClient, storage: storage),
      );
      await expectLater(
        () => repo.login(
          const LoginRequestModel(slug: 'sample-bistro', pin: '1234'),
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.message, 'message', AppStrings.invalidResponseError),
        ),
      );
    });

    test('5. HTTP 404 maps to not found error', () async {
      final storage = InMemoryKeyValueStore();
      final mockClient = MockClient((_) async => http.Response('{}', 404));
      final repo = AuthRepositoryImpl(
        buildService(client: mockClient, storage: storage),
      );

      await expectLater(
        () => repo.login(
          const LoginRequestModel(slug: 'missing-shop', pin: '1234'),
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 404)
              .having((e) => e.message, 'message', AppStrings.notFoundError),
        ),
      );
    });

    test('6. HTTP 429 maps to rate limit error', () async {
      final storage = InMemoryKeyValueStore();
      final mockClient = MockClient((_) async => http.Response('{}', 429));
      final repo = AuthRepositoryImpl(
        buildService(client: mockClient, storage: storage),
      );

      await expectLater(
        () => repo.login(
          const LoginRequestModel(slug: 'sample-bistro', pin: '1234'),
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 429)
              .having(
                (e) => e.message,
                'message',
                AppStrings.tooManyAttemptsError,
              ),
        ),
      );
    });

    test('7. HTTP 500 maps to server error', () async {
      final storage = InMemoryKeyValueStore();
      final mockClient = MockClient((_) async => http.Response('{}', 500));
      final repo = AuthRepositoryImpl(
        buildService(client: mockClient, storage: storage),
      );

      await expectLater(
        () => repo.login(
          const LoginRequestModel(slug: 'sample-bistro', pin: '1234'),
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 500)
              .having((e) => e.message, 'message', AppStrings.serverError),
        ),
      );
    });

    test('8. network failure and timeout raise structured ApiException',
        () async {
      final storage = InMemoryKeyValueStore();
      final offlineClient = MockClient(
        (_) async => throw const SocketException('No route to host'),
      );
      final repo = AuthRepositoryImpl(
        buildService(client: offlineClient, storage: storage),
      );
      await expectLater(
        () => repo.login(
          const LoginRequestModel(slug: 'sample-bistro', pin: '1234'),
        ),
        throwsA(
          isA<ApiException>().having((e) => e.isNetworkError, 'isNetworkError', true),
        ),
      );

      final slowClient = MockClient(
        (_) async => throw TimeoutException('timed out'),
      );
      final slowRepo = AuthRepositoryImpl(
        buildService(client: slowClient, storage: storage),
      );
      await expectLater(
        () => slowRepo.login(
          const LoginRequestModel(slug: 'sample-bistro', pin: '1234'),
        ),
        throwsA(
          isA<ApiException>().having((e) => e.isTimeout, 'isTimeout', true),
        ),
      );
    });

    test('11 & 12. session restoration succeeds when valid and clears on 401',
        () async {
      final storage = InMemoryKeyValueStore();
      final cookieStore = CookieStore(storage: storage);
      await cookieStore.saveFromSetCookieHeader(
        Uri.parse('$baseUrl/api/admin/login'),
        sessionCookieHeader,
      );

      var status = 200;
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/admin/check-session') {
          if (status == 200) {
            return http.Response(
              jsonEncode({
                'authenticated': true,
                'restaurantId': 'rest_1',
                'restaurantSlug': 'sample-bistro',
                'adminUserId': 'admin_1',
              }),
              200,
            );
          }
          return http.Response(jsonEncode({'error': 'SESSION_EXPIRED'}), 401);
        }
        if (request.url.path == '/api/sample-bistro/admin/bootstrap') {
          return http.Response(
            jsonEncode({
              'restaurant': {
                'id': 'rest_1',
                'slug': 'sample-bistro',
                'nameEn': 'Sample Bistro',
              },
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final api = ApiService(
        config: ApiConfig(baseUrl: baseUrl),
        cookieStore: cookieStore,
        client: mockClient,
      );
      final repo = AuthRepositoryImpl(api);
      final sessionVm = SessionViewModel(authRepository: repo, apiService: api);

      // Valid restoration.
      expect(await sessionVm.restoreSession(), isTrue);
      expect(sessionVm.isAuthenticated.value, isTrue);
      expect(sessionVm.restaurant.value?.slug, 'sample-bistro');

      // Expired session on resume clears cookies and auth state.
      status = 401;
      await sessionVm.recheckSessionOnResume();
      expect(sessionVm.isAuthenticated.value, isFalse);
      expect(await repo.hasStoredSessionCookie(), isFalse);
    });

    test('13 & 15. restaurant session mismatch (403) clears session', () async {
      final storage = InMemoryKeyValueStore();
      final cookieStore = CookieStore(storage: storage);
      await cookieStore.saveFromSetCookieHeader(
        Uri.parse('$baseUrl/api/admin/login'),
        sessionCookieHeader,
      );

      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/other-restaurant/admin/bootstrap') {
          return http.Response(
            jsonEncode({'error': 'SESSION_RESTAURANT_MISMATCH'}),
            403,
          );
        }
        return http.Response('{}', 404);
      });

      final api = ApiService(
        config: ApiConfig(baseUrl: baseUrl),
        cookieStore: cookieStore,
        client: mockClient,
      );
      final repo = AuthRepositoryImpl(api);
      final sessionVm = SessionViewModel(authRepository: repo, apiService: api);
      sessionVm.onInit();

      await expectLater(
        () => repo.fetchBootstrapRestaurant('other-restaurant'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 403)),
      );
      expect(sessionVm.isAuthenticated.value, isFalse);
      expect(sessionVm.sessionNotice.value, AppStrings.sessionMismatchError);
      expect(await repo.hasStoredSessionCookie(), isFalse);
      sessionVm.onClose();
    });

    test('14. logout clears cookie and state even when network fails', () async {
      final storage = InMemoryKeyValueStore();
      final cookieStore = CookieStore(storage: storage);
      await cookieStore.saveFromSetCookieHeader(
        Uri.parse('$baseUrl/api/admin/login'),
        sessionCookieHeader,
      );

      final failingClient = MockClient(
        (_) async => throw const SocketException('offline'),
      );
      final api = ApiService(
        config: ApiConfig(baseUrl: baseUrl),
        cookieStore: cookieStore,
        client: failingClient,
      );
      final repo = AuthRepositoryImpl(api);
      final sessionVm = SessionViewModel(authRepository: repo, apiService: api);
      final loginVm = LoginViewModel(
        authRepository: repo,
        sessionViewModel: sessionVm,
      );

      await loginVm.logout();
      expect(sessionVm.isAuthenticated.value, isFalse);
      expect(await repo.hasStoredSessionCookie(), isFalse);
      loginVm.onClose();
    });

    test('3. empty slug fails validation without calling backend', () async {
      var networkCalled = false;
      final storage = InMemoryKeyValueStore();
      final mockClient = MockClient((_) async {
        networkCalled = true;
        return http.Response('{}', 200);
      });
      final api = ApiService(
        config: ApiConfig(baseUrl: baseUrl),
        cookieStore: CookieStore(storage: storage),
        client: mockClient,
      );
      final repo = AuthRepositoryImpl(api);
      final sessionVm = SessionViewModel(authRepository: repo, apiService: api);
      final loginVm = LoginViewModel(
        authRepository: repo,
        sessionViewModel: sessionVm,
      );

      loginVm.pinController.text = '1234';
      await loginVm.submitLogin();

      expect(networkCalled, isFalse);
      expect(loginVm.slugError.value, AppStrings.slugRequiredError);
      loginVm.onClose();
    });
  });
}
