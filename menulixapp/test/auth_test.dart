import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:menulixapp/localizations/app_strings.dart';
import 'package:menulixapp/models/auth_user_model.dart';
import 'package:menulixapp/services/api_config.dart';
import 'package:menulixapp/services/api_service.dart';
import 'package:menulixapp/services/auth_repository.dart';
import 'package:menulixapp/services/firebase_auth_client.dart';
import 'package:menulixapp/services/validators.dart';
import 'package:menulixapp/view_models/auth_viewmodel.dart';
import 'package:menulixapp/view_models/session_viewmodel.dart';

class FakeFirebaseAuthClient implements FirebaseAuthClient {
  AuthUserModel? user;
  String? idToken = 'fake-id-token';
  bool throwInvalidCredentials = false;
  bool throwGoogleCancelled = false;
  bool throwNetworkFailure = false;
  int verificationEmailsSent = 0;
  int passwordResetsSent = 0;
  int signOutCount = 0;

  final StreamController<AuthUserModel?> _controller =
      StreamController<AuthUserModel?>.broadcast();

  @override
  AuthUserModel? get currentUser => user;

  @override
  Stream<AuthUserModel?> get authStateChanges => _controller.stream;

  @override
  Future<AuthUserModel> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (throwNetworkFailure) {
      throw const AuthFailure(
        message: AppStrings.networkUnavailableError,
        isNetworkError: true,
      );
    }
    user = AuthUserModel(
      uid: 'uid-new',
      email: email,
      emailVerified: false,
      displayName: fullName,
    );
    _controller.add(user);
    return user!;
  }

  @override
  Future<AuthUserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (throwNetworkFailure) {
      throw const AuthFailure(
        message: AppStrings.networkUnavailableError,
        isNetworkError: true,
      );
    }
    if (throwInvalidCredentials) {
      throw const AuthFailure(
        message: AppStrings.invalidCredentialsError,
        code: 'invalid-credential',
      );
    }
    _controller.add(user);
    return user!;
  }

  @override
  Future<AuthUserModel> signInWithGoogle() async {
    if (throwGoogleCancelled) {
      throw const AuthFailure(
        message: AppStrings.googleSignInCancelledError,
        code: 'cancelled',
        isCancelled: true,
      );
    }
    user = const AuthUserModel(
      uid: 'uid-google',
      email: 'google@menulix.app',
      emailVerified: true,
      displayName: 'Google Admin',
    );
    _controller.add(user);
    return user!;
  }

  @override
  Future<void> sendEmailVerification() async {
    verificationEmailsSent++;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    passwordResetsSent++;
  }

  @override
  Future<AuthUserModel?> reloadCurrentUser() async => user;

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async => idToken;

  @override
  Future<void> signOut() async {
    signOutCount++;
    user = null;
    idToken = null;
    _controller.add(null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Get.testMode = true;

  tearDown(() {
    Get.reset();
  });

  group('Validators', () {
    test('validates name, email, password, and confirm password', () {
      expect(Validators.validateName(''), AppStrings.nameRequiredError);
      expect(Validators.validateName('A'), AppStrings.nameTooShortError);
      expect(Validators.validateName('Ali'), isNull);

      expect(Validators.validateEmail(''), AppStrings.emailRequiredError);
      expect(Validators.validateEmail('bad-email'), AppStrings.emailInvalidError);
      expect(Validators.validateEmail('admin@menulix.app'), isNull);

      expect(Validators.validatePassword(''), AppStrings.passwordRequiredError);
      expect(
        Validators.validatePassword('1234567'),
        AppStrings.passwordTooShortError,
      );
      expect(Validators.validatePassword('StrongPass1'), isNull);

      expect(
        Validators.validateConfirmPassword('StrongPass1', 'Mismatch1'),
        AppStrings.passwordsDoNotMatchError,
      );
      expect(
        Validators.validateConfirmPassword('StrongPass1', 'StrongPass1'),
        isNull,
      );
    });
  });

  group('Firebase Auth & Backend Authorization', () {
    ({
      FakeFirebaseAuthClient fakeAuth,
      SessionViewModel sessionVm,
      AuthViewModel authVm,
    }) buildHarness(MockClient client) {
      final fakeAuth = FakeFirebaseAuthClient();
      final api = ApiService(
        config: ApiConfig(baseUrl: 'https://menulix.netlify.app'),
        client: client,
      );
      final repo = AuthRepositoryImpl(
        firebaseAuthClient: fakeAuth,
        apiService: api,
      );
      final sessionVm = SessionViewModel(
        authRepository: repo,
        apiService: api,
      );
      sessionVm.onInit();
      final authVm = AuthViewModel(
        authRepository: repo,
        sessionViewModel: sessionVm,
      );
      return (fakeAuth: fakeAuth, sessionVm: sessionVm, authVm: authVm);
    }

    MockClient authorizedBackend() {
      return MockClient((request) async {
        if (request.url.path == '/api/admin/check-session') {
          expect(request.headers['authorization'], 'Bearer fake-id-token');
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
        return http.Response(
          jsonEncode({
            'restaurant': {
              'id': 'rest-1',
              'slug': 'sample-bistro',
              'nameEn': 'Sample Bistro',
            },
          }),
          200,
        );
      });
    }

    test('email registration skips email verification and moves to onboarding',
        () async {
      final h = buildHarness(
        MockClient((request) async {
          if (request.url.path == '/api/admin/check-session') {
            return http.Response(
              jsonEncode({'error': 'ADMIN_NOT_AUTHORIZED'}),
              403,
            );
          }
          return http.Response('{}', 404);
        }),
      );
      h.authVm.registerNameController.text = 'Ali Karim';
      h.authVm.registerEmailController.text = 'ali@menulix.app';
      h.authVm.registerPasswordController.text = 'StrongPass1';
      h.authVm.registerConfirmPasswordController.text = 'StrongPass1';

      await h.authVm.registerWithEmail();

      expect(h.fakeAuth.verificationEmailsSent, 0);
      expect(h.sessionVm.status.value, AuthStatus.pendingOnboarding);
      expect(h.authVm.canResendVerification.value, isFalse);

      h.authVm.onClose();
      h.sessionVm.onClose();
    });

    test('unverified email login succeeds and authorizes against backend',
        () async {
      final h = buildHarness(authorizedBackend());
      h.fakeAuth.user = const AuthUserModel(
        uid: 'uid-unverified',
        email: 'unverified@menulix.app',
        emailVerified: false,
      );
      h.authVm.loginEmailController.text = 'unverified@menulix.app';
      h.authVm.loginPasswordController.text = 'StrongPass1';

      await h.authVm.signInWithEmail();

      expect(h.sessionVm.status.value, AuthStatus.authorized);
      expect(h.sessionVm.session.value?.restaurantSlug, 'sample-bistro');

      h.authVm.onClose();
      h.sessionVm.onClose();
    });

    test('verified email login authorizes against backend with Bearer token',
        () async {
      final h = buildHarness(authorizedBackend());
      h.fakeAuth.user = const AuthUserModel(
        uid: 'uid-1',
        email: 'admin@menulix.app',
        emailVerified: true,
      );
      h.authVm.loginEmailController.text = 'admin@menulix.app';
      h.authVm.loginPasswordController.text = 'StrongPass1';

      await h.authVm.signInWithEmail();

      expect(h.sessionVm.status.value, AuthStatus.authorized);
      expect(h.sessionVm.session.value?.restaurantSlug, 'sample-bistro');
      expect(h.authVm.successTitle.value, AppStrings.authenticatedTitle);

      h.authVm.onClose();
      h.sessionVm.onClose();
    });

    test('invalid credentials show friendly error', () async {
      final h = buildHarness(authorizedBackend());
      h.fakeAuth.throwInvalidCredentials = true;
      h.authVm.loginEmailController.text = 'admin@menulix.app';
      h.authVm.loginPasswordController.text = 'wrong';

      await h.authVm.signInWithEmail();

      expect(h.sessionVm.isAuthenticated, isFalse);
      expect(h.authVm.errorMessage.value, AppStrings.invalidCredentialsError);

      h.authVm.onClose();
      h.sessionVm.onClose();
    });

    test('Google Sign-In success authorizes new user as pending onboarding',
        () async {
      final unauthorizedClient = MockClient((_) async {
        return http.Response(
          jsonEncode({'error': 'ADMIN_NOT_AUTHORIZED'}),
          403,
        );
      });
      final h = buildHarness(unauthorizedClient);

      await h.authVm.signInWithGoogle();

      expect(h.sessionVm.status.value, AuthStatus.pendingOnboarding);
      expect(h.authVm.errorMessage.value, isNull);

      h.authVm.onClose();
      h.sessionVm.onClose();
    });

    test('Google Sign-In cancellation shows cancelled message', () async {
      final h = buildHarness(authorizedBackend());
      h.fakeAuth.throwGoogleCancelled = true;

      await h.authVm.signInWithGoogle();

      expect(h.sessionVm.isAuthenticated, isFalse);
      expect(h.authVm.errorMessage.value, AppStrings.googleSignInCancelledError);

      h.authVm.onClose();
      h.sessionVm.onClose();
    });

    test('Forgot Password calls sendPasswordResetEmail', () async {
      final h = buildHarness(authorizedBackend());
      h.authVm.loginEmailController.text = 'admin@menulix.app';

      await h.authVm.sendPasswordReset();

      expect(h.fakeAuth.passwordResetsSent, 1);
      expect(h.authVm.successTitle.value, AppStrings.passwordResetTitle);

      h.authVm.onClose();
      h.sessionVm.onClose();
    });

    test('session restoration succeeds when backend authorizes token', () async {
      final h = buildHarness(authorizedBackend());
      h.fakeAuth.user = const AuthUserModel(
        uid: 'uid-1',
        email: 'admin@menulix.app',
        emailVerified: true,
      );

      final result = await h.sessionVm.restoreSession();

      expect(result, AuthStatus.authorized);
      expect(h.sessionVm.restaurant.value?.slug, 'sample-bistro');

      h.authVm.onClose();
      h.sessionVm.onClose();
    });

    test('expired token (401) signs out and clears session state', () async {
      final expiredClient = MockClient((_) async {
        return http.Response(jsonEncode({'error': 'SESSION_EXPIRED'}), 401);
      });
      final h = buildHarness(expiredClient);
      h.fakeAuth.user = const AuthUserModel(
        uid: 'uid-1',
        email: 'admin@menulix.app',
        emailVerified: true,
      );

      final result = await h.sessionVm.restoreSession();

      expect(result, AuthStatus.unauthenticated);
      expect(h.fakeAuth.signOutCount, 1);
      expect(h.sessionVm.sessionNotice.value, AppStrings.sessionExpiredMessage);

      h.authVm.onClose();
      h.sessionVm.onClose();
    });

    test('403 ADMIN_NOT_AUTHORIZED keeps Firebase session for onboarding',
        () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({'error': 'ADMIN_NOT_AUTHORIZED'}),
          403,
        );
      });
      final h = buildHarness(client);
      h.fakeAuth.user = const AuthUserModel(
        uid: 'uid-1',
        email: 'owner@menulix.app',
        emailVerified: true,
      );

      await h.sessionVm.handleUnauthorized(
        statusCode: 403,
        errorCode: 'ADMIN_NOT_AUTHORIZED',
      );

      expect(h.fakeAuth.signOutCount, 0);
      expect(h.sessionVm.status.value, AuthStatus.pendingOnboarding);
      expect(h.sessionVm.session.value, isNull);

      h.authVm.onClose();
      h.sessionVm.onClose();
    });

    test('403 SESSION_RESTAURANT_MISMATCH preserves authorized session',
        () async {
      final h = buildHarness(authorizedBackend());
      h.fakeAuth.user = const AuthUserModel(
        uid: 'uid-1',
        email: 'admin@menulix.app',
        emailVerified: true,
      );

      final result = await h.sessionVm.restoreSession();
      expect(result, AuthStatus.authorized);

      await h.sessionVm.handleUnauthorized(
        statusCode: 403,
        errorCode: 'SESSION_RESTAURANT_MISMATCH',
      );

      expect(h.fakeAuth.signOutCount, 0);
      expect(h.sessionVm.status.value, AuthStatus.authorized);
      expect(h.sessionVm.session.value?.restaurantSlug, 'sample-bistro');
      expect(h.sessionVm.sessionNotice.value, AppStrings.sessionMismatchError);

      h.authVm.onClose();
      h.sessionVm.onClose();
    });

    test('logout signs out from Firebase/Google and clears state', () async {
      final h = buildHarness(authorizedBackend());
      h.fakeAuth.user = const AuthUserModel(
        uid: 'uid-1',
        email: 'admin@menulix.app',
        emailVerified: true,
      );

      await h.sessionVm.restoreSession();
      expect(h.sessionVm.isAuthenticated, isTrue);

      await h.authVm.logout();
      expect(h.fakeAuth.signOutCount, 1);
      expect(h.sessionVm.isAuthenticated, isFalse);
      expect(h.sessionVm.session.value, isNull);

      h.authVm.onClose();
      h.sessionVm.onClose();
    });

    test('network failure returns structured ApiException message', () async {
      final offlineClient = MockClient(
        (_) async => throw const SocketException('offline'),
      );
      final h = buildHarness(offlineClient);
      h.fakeAuth.user = const AuthUserModel(
        uid: 'uid-1',
        email: 'admin@menulix.app',
        emailVerified: true,
      );
      h.authVm.loginEmailController.text = 'admin@menulix.app';
      h.authVm.loginPasswordController.text = 'StrongPass1';

      await h.authVm.signInWithEmail();

      expect(h.authVm.errorMessage.value, AppStrings.networkUnavailableError);

      h.authVm.onClose();
      h.sessionVm.onClose();
    });
  });
}
