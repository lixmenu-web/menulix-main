import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../models/admin_session_model.dart';
import '../models/auth_user_model.dart';
import '../models/restaurant_model.dart';
import '../services/api_service.dart';
import '../services/auth_repository.dart';
import '../services/firebase_auth_client.dart';
import '../views/app_routes.dart';

/// Represents the current authentication & authorization lifecycle state.
enum AuthStatus {
  unauthenticated,
  emailUnverified,
  pendingOnboarding,
  authorized,
}

/// Centralized session controller backed by Firebase Auth + backend verification.
///
/// Firebase proves identity; the Next.js backend remains authoritative for
/// Restaurant Admin permissions and tenant isolation.
class SessionViewModel extends GetxController with WidgetsBindingObserver {
  SessionViewModel({
    required AuthRepository authRepository,
    required ApiService apiService,
  })  : _authRepository = authRepository,
        _apiService = apiService;

  final AuthRepository _authRepository;
  final ApiService _apiService;

  final Rx<AuthStatus> status = AuthStatus.unauthenticated.obs;
  final Rxn<AuthUserModel> firebaseUser = Rxn<AuthUserModel>();
  final Rxn<AdminSessionModel> session = Rxn<AdminSessionModel>();
  final Rxn<RestaurantModel> restaurant = Rxn<RestaurantModel>();
  final RxBool isCheckingSession = false.obs;
  final RxnString sessionNotice = RxnString();

  StreamSubscription<AuthUserModel?>? _authSub;
  bool _isHandlingUnauthorized = false;

  bool get isAuthenticated => status.value == AuthStatus.authorized;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);

    _apiService.tokenProvider = ({bool forceRefresh = false}) =>
        _authRepository.getIdToken(forceRefresh: forceRefresh);

    _apiService.onUnauthorized = (statusCode, errorCode, _) async {
      await handleUnauthorized(statusCode: statusCode, errorCode: errorCode);
    };

    _authSub = _authRepository.authStateChanges.listen((user) {
      firebaseUser.value = user;
      if (user == null && status.value != AuthStatus.unauthenticated) {
        _clearState();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && firebaseUser.value != null) {
      revalidateCurrentUser();
    }
  }

  /// Restores Firebase auth state on startup and verifies backend authorization.
  Future<AuthStatus> restoreSession() async {
    if (isCheckingSession.value) return status.value;
    isCheckingSession.value = true;

    try {
      final current = _authRepository.currentUser;
      if (current == null) {
        _clearState();
        return AuthStatus.unauthenticated;
      }

      AuthUserModel? reloaded;
      try {
        reloaded = await _authRepository.reloadCurrentUser();
      } on AuthFailure {
        // Offline or revoked — keep checking safely without crashing startup.
        reloaded = current;
      }

      if (reloaded == null) {
        _clearState();
        return AuthStatus.unauthenticated;
      }

      firebaseUser.value = reloaded;
      return await revalidateCurrentUser(forceRefreshToken: false);
    } finally {
      isCheckingSession.value = false;
    }
  }

  /// Re-checks email verification and backend restaurant authorization.
  Future<AuthStatus> revalidateCurrentUser({
    bool forceRefreshToken = false,
  }) async {
    final user = _authRepository.currentUser;
    if (user == null) {
      _clearState();
      return AuthStatus.unauthenticated;
    }

    firebaseUser.value = user;
    if (!user.emailVerified) {
      session.value = null;
      restaurant.value = null;
      status.value = AuthStatus.emailUnverified;
      return AuthStatus.emailUnverified;
    }

    try {
      final verified = await _authRepository.verifyBackendAuthorization(
        forceRefreshToken: forceRefreshToken,
      );
      setAuthorizedSession(user: user, verifiedSession: verified);
      await _loadRestaurantBootstrap(verified.restaurantSlug);
      return AuthStatus.authorized;
    } on ApiException catch (e) {
      if (e.errorCode == 'EMAIL_NOT_VERIFIED') {
        session.value = null;
        restaurant.value = null;
        status.value = AuthStatus.emailUnverified;
        return AuthStatus.emailUnverified;
      }
      if (e.errorCode == 'ADMIN_NOT_AUTHORIZED' ||
          e.errorCode == 'SESSION_RESTAURANT_MISMATCH') {
        session.value = null;
        restaurant.value = null;
        status.value = AuthStatus.pendingOnboarding;
        sessionNotice.value = AppStrings.pendingOnboardingMessage;
        return AuthStatus.pendingOnboarding;
      }
      if (e.statusCode == 401) {
        await handleUnauthorized(
          statusCode: e.statusCode ?? 401,
          errorCode: e.errorCode,
        );
        return AuthStatus.unauthenticated;
      }
      rethrow;
    }
  }

  void setAuthorizedSession({
    required AuthUserModel user,
    required AdminSessionModel verifiedSession,
    RestaurantModel? restaurantInfo,
  }) {
    firebaseUser.value = user;
    session.value = verifiedSession;
    status.value = AuthStatus.authorized;
    sessionNotice.value = null;
    if (restaurantInfo != null) {
      restaurant.value = restaurantInfo;
    }
  }

  void setPendingOnboarding(AuthUserModel user) {
    firebaseUser.value = user;
    session.value = null;
    restaurant.value = null;
    status.value = AuthStatus.pendingOnboarding;
    sessionNotice.value = AppStrings.pendingOnboardingMessage;
  }

  void setEmailUnverified(AuthUserModel user) {
    firebaseUser.value = user;
    session.value = null;
    restaurant.value = null;
    status.value = AuthStatus.emailUnverified;
  }

  /// Handles HTTP 401/403 from protected backend APIs once without redirect loops.
  Future<void> handleUnauthorized({
    required int statusCode,
    String? errorCode,
  }) async {
    if (_isHandlingUnauthorized) return;
    _isHandlingUnauthorized = true;

    try {
      if (errorCode == 'ADMIN_NOT_AUTHORIZED' ||
          errorCode == 'SESSION_RESTAURANT_MISMATCH') {
        session.value = null;
        restaurant.value = null;
        status.value = AuthStatus.pendingOnboarding;
        sessionNotice.value = AppStrings.sessionMismatchError;
      } else {
        await _authRepository.signOut();
        _clearState();
        sessionNotice.value = AppStrings.sessionExpiredMessage;
      }

      if (Get.currentRoute != AppRoutes.login &&
          Get.currentRoute != AppRoutes.splash) {
        _redirectToLogin();
      }
    } finally {
      _isHandlingUnauthorized = false;
    }
  }

  /// Signs out from Firebase and Google, clears restaurant state, and navigates to Login.
  Future<void> logout() async {
    try {
      await _authRepository.signOut();
    } finally {
      _clearState();
      sessionNotice.value = null;
      if (Get.currentRoute != AppRoutes.login) {
        _redirectToLogin();
      }
    }
  }

  void _redirectToLogin() {
    if (Get.key.currentState != null) {
      Get.offAllNamed<void>(AppRoutes.login);
    }
  }

  Future<void> _loadRestaurantBootstrap(String slug) async {
    try {
      final info = await _authRepository.fetchBootstrapRestaurant(slug);
      if (info != null && info.slug == slug) {
        restaurant.value = info;
      }
    } on ApiException {
      // Optional branding metadata; authorization already succeeded.
    }
  }

  void _clearState() {
    firebaseUser.value = null;
    session.value = null;
    restaurant.value = null;
    status.value = AuthStatus.unauthenticated;
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _authSub?.cancel();
    _apiService.onUnauthorized = null;
    _apiService.tokenProvider = null;
    super.onClose();
  }
}
