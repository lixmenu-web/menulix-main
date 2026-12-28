import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:menulixapp/localizations/app_strings.dart';
import 'package:menulixapp/main.dart';
import 'package:menulixapp/models/auth_user_model.dart';
import 'package:menulixapp/services/api_config.dart';
import 'package:menulixapp/services/api_service.dart';
import 'package:menulixapp/services/auth_repository.dart';
import 'package:menulixapp/services/firebase_auth_client.dart';
import 'package:menulixapp/theme/app_constants.dart';
import 'package:menulixapp/view_models/session_viewmodel.dart';
import 'package:menulixapp/views/app_routes.dart';

class _FakeFirebaseClient implements FirebaseAuthClient {
  AuthUserModel? _user;
  final _stream = StreamController<AuthUserModel?>.broadcast();

  @override
  AuthUserModel? get currentUser => _user;

  @override
  Stream<AuthUserModel?> get authStateChanges => _stream.stream;

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async => 'tok';

  @override
  Future<AuthUserModel> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _user = AuthUserModel(
      uid: 'uid-new',
      email: email,
      emailVerified: false,
      displayName: fullName,
    );
    _stream.add(_user);
    return _user!;
  }

  @override
  Future<AuthUserModel?> reloadCurrentUser() async => _user;

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<AuthUserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _user = AuthUserModel(
      uid: 'uid-1',
      email: email,
      emailVerified: true,
    );
    _stream.add(_user);
    return _user!;
  }

  @override
  Future<AuthUserModel> signInWithGoogle() async {
    _user = const AuthUserModel(
      uid: 'uid-google',
      email: 'g@menulix.app',
      emailVerified: true,
    );
    _stream.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _stream.add(null);
  }
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  tearDown(() {
    Get.reset();
  });

  void registerMockDependencies() {
    final fakeAuth = _FakeFirebaseClient();
    final mockClient = MockClient((request) async {
      if (request.url.path == '/api/admin/check-session') {
        return http.Response(
          jsonEncode({
            'authenticated': true,
            'restaurantId': 'rest-1',
            'restaurantSlug': 'sample-bistro',
            'adminUserId': 'admin-1',
            'firebaseUid': 'uid-1',
            'email': 'admin@menulix.app',
            'emailVerified': true,
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final api = ApiService(
      config: ApiConfig(baseUrl: 'https://menulix.netlify.app'),
      client: mockClient,
    );
    final repo = AuthRepositoryImpl(
      firebaseAuthClient: fakeAuth,
      apiService: api,
    );
    Get.put<ApiConfig>(api.config, permanent: true);
    Get.put<FirebaseAuthClient>(fakeAuth, permanent: true);
    Get.put<ApiService>(api, permanent: true);
    Get.put<AuthRepository>(repo, permanent: true);
    Get.put<SessionViewModel>(
      SessionViewModel(authRepository: repo, apiService: api),
      permanent: true,
    );
  }

  testWidgets('shows splash for 5 seconds then replaces with Firebase login',
      (tester) async {
    registerMockDependencies();
    await tester.pumpWidget(const MenulixApp());

    expect(Get.currentRoute, AppRoutes.splash);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    expect(Get.currentRoute, AppRoutes.splash);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.login);
    expect(find.text(AppStrings.loginTitle), findsOneWidget);
    expect(find.text(AppStrings.continueWithGoogle), findsOneWidget);
    expect(find.text(AppStrings.forgotPassword), findsOneWidget);

    final canPop = Navigator.of(tester.element(find.text(AppStrings.loginTitle)))
        .canPop();
    expect(canPop, isFalse);
  });

  testWidgets('navigates between Login and Register using named routes',
      (tester) async {
    registerMockDependencies();
    await tester.pumpWidget(const MenulixApp());
    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(AppStrings.createAccountLink));
    await tester.tap(find.text(AppStrings.createAccountLink));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.register);
    expect(find.text(AppStrings.fullNameLabel), findsOneWidget);
    expect(find.text(AppStrings.confirmPasswordLabel), findsOneWidget);
  });
}
