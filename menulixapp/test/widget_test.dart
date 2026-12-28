import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:menulixapp/localizations/app_strings.dart';
import 'package:menulixapp/main.dart';
import 'package:menulixapp/services/api_config.dart';
import 'package:menulixapp/services/api_service.dart';
import 'package:menulixapp/services/auth_repository.dart';
import 'package:menulixapp/services/cookie_store.dart';
import 'package:menulixapp/services/validators.dart';
import 'package:menulixapp/theme/app_constants.dart';
import 'package:menulixapp/view_models/session_viewmodel.dart';
import 'package:menulixapp/views/app_routes.dart';

class _TestMemoryStore implements KeyValueStore {
  final Map<String, String> _data = <String, String>{};

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;
}

void main() {
  tearDown(() {
    Get.reset();
  });

  group('Validators', () {
    test('normalizes and validates restaurant slug', () {
      expect(Validators.validateSlug(''), AppStrings.slugRequiredError);
      expect(Validators.validateSlug('admin'), AppStrings.slugReservedError);
      expect(
        Validators.validateSlug('super-admin'),
        AppStrings.slugReservedError,
      );
      expect(
        Validators.validateSlug('invalid slug!'),
        AppStrings.slugInvalidFormatError,
      );
      expect(Validators.validateSlug('  Sample-Bistro '), isNull);
    });

    test('sanitizes and validates 4-digit PIN', () {
      expect(Validators.sanitizePin('1a2b3c4d5'), '1234');
      expect(Validators.validatePin(''), AppStrings.pinRequiredError);
      expect(Validators.validatePin('123'), AppStrings.pinLengthError);
      expect(Validators.validatePin('1234'), isNull);
    });
  });

  group('Splash -> Login Flow', () {
    void registerMockBackend() {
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
            headers: {
              'set-cookie':
                  'admin_session=tok; Path=/; Max-Age=3600; Secure; HttpOnly',
            },
          );
        }
        if (request.url.path == '/api/admin/check-session') {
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

      final api = ApiService(
        config: ApiConfig(baseUrl: 'https://menulix.netlify.app'),
        cookieStore: CookieStore(storage: _TestMemoryStore()),
        client: mockClient,
      );
      final repo = AuthRepositoryImpl(api);
      Get.put<ApiService>(api, permanent: true);
      Get.put<AuthRepository>(repo, permanent: true);
      Get.put<SessionViewModel>(
        SessionViewModel(authRepository: repo, apiService: api),
        permanent: true,
      );
    }

    testWidgets('shows splash for 5 seconds then replaces with login',
        (tester) async {
      registerMockBackend();
      await tester.pumpWidget(const MenulixApp());

      expect(Get.currentRoute, AppRoutes.splash);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(AppStrings.splashLoadingLabel), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      expect(Get.currentRoute, AppRoutes.splash);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, AppRoutes.login);
      expect(find.text(AppStrings.loginTitle), findsOneWidget);

      final canPop = Navigator.of(tester.element(find.text(AppStrings.loginTitle)))
          .canPop();
      expect(canPop, isFalse);
    });

    testWidgets('validates slug and 4-digit PIN and authenticates via mock API',
        (tester) async {
      registerMockBackend();
      await tester.pumpWidget(const MenulixApp());
      await tester.pump(AppConstants.splashDuration);
      await tester.pumpAndSettle();

      final loginButtonFinder = find.widgetWithText(
        ElevatedButton,
        AppStrings.loginButton,
      );
      expect(tester.widget<ElevatedButton>(loginButtonFinder).onPressed, isNull);

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'sample-bistro');
      await tester.enterText(textFields.at(1), '12ab34');
      await tester.pump();

      expect(
        tester.widget<TextField>(textFields.at(1)).controller?.text,
        '1234',
      );
      expect(
        tester.widget<ElevatedButton>(loginButtonFinder).onPressed,
        isNotNull,
      );

      await tester.tap(loginButtonFinder);
      await tester.pumpAndSettle();

      expect(
        find.text('${AppStrings.authenticatedTitle}: sample-bistro'),
        findsOneWidget,
      );
      expect(find.text(AppStrings.sessionActiveMessage), findsOneWidget);
    });
  });
}
