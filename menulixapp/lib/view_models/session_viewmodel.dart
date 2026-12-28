import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../models/admin_session_model.dart';
import '../models/restaurant_model.dart';
import '../services/api_service.dart';
import '../services/auth_repository.dart';
import '../views/app_routes.dart';

/// Centralized Restaurant Admin session controller.
///
/// Treats the backend (`GET /api/admin/check-session`) as the sole authority
/// for authentication and restaurant scoping. Rechecks session on app resume
/// and guards against repeated 401/403 redirect loops.
class SessionViewModel extends GetxController with WidgetsBindingObserver {
  SessionViewModel({
    required AuthRepository authRepository,
    required ApiService apiService,
  })  : _authRepository = authRepository,
        _apiService = apiService;

  final AuthRepository _authRepository;
  final ApiService _apiService;

  final Rxn<AdminSessionModel> session = Rxn<AdminSessionModel>();
  final Rxn<RestaurantModel> restaurant = Rxn<RestaurantModel>();
  final RxBool isAuthenticated = false.obs;
  final RxBool isCheckingSession = false.obs;
  final RxnString sessionNotice = RxnString();

  bool _isHandlingUnauthorized = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _apiService.onUnauthorized = (statusCode, _) async {
      await handleUnauthorized(
        message: statusCode == 403
            ? AppStrings.sessionMismatchError
            : AppStrings.sessionExpiredMessage,
      );
    };
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && isAuthenticated.value) {
      recheckSessionOnResume();
    }
  }

  /// Restores an existing session cookie on app startup if valid on the server.
  Future<bool> restoreSession() async {
    if (isCheckingSession.value) return isAuthenticated.value;
    isCheckingSession.value = true;

    try {
      final verified = await _authRepository.checkSession();
      if (verified == null) {
        await _clearState();
        return false;
      }

      setVerifiedSession(verified);
      await _loadRestaurantBootstrap(verified.restaurantSlug);
      return true;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _clearState();
      }
      return false;
    } finally {
      isCheckingSession.value = false;
    }
  }

  /// Rechecks the current session when the app returns to the foreground.
  Future<void> recheckSessionOnResume() async {
    if (isCheckingSession.value) return;
    isCheckingSession.value = true;

    try {
      final verified = await _authRepository.checkSession();
      if (verified == null) {
        await handleUnauthorized(message: AppStrings.sessionExpiredMessage);
        return;
      }

      final previousSlug = session.value?.restaurantSlug;
      if (previousSlug != null && previousSlug != verified.restaurantSlug) {
        await handleUnauthorized(message: AppStrings.sessionMismatchError);
        return;
      }

      setVerifiedSession(verified);
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await handleUnauthorized(message: AppStrings.sessionExpiredMessage);
      }
    } finally {
      isCheckingSession.value = false;
    }
  }

  void setVerifiedSession(
    AdminSessionModel verifiedSession, {
    RestaurantModel? restaurantInfo,
  }) {
    session.value = verifiedSession;
    isAuthenticated.value = true;
    sessionNotice.value = null;
    if (restaurantInfo != null) {
      restaurant.value = restaurantInfo;
    }
  }

  /// Handles HTTP 401/403 responses once without duplicate navigation.
  Future<void> handleUnauthorized({String? message}) async {
    if (_isHandlingUnauthorized) return;
    _isHandlingUnauthorized = true;

    try {
      await _authRepository.clearLocalSession();
      await _clearState();
      sessionNotice.value = message ?? AppStrings.sessionExpiredMessage;

      if (Get.currentRoute != AppRoutes.login &&
          Get.currentRoute != AppRoutes.splash) {
        _redirectToLogin();
      }
    } finally {
      _isHandlingUnauthorized = false;
    }
  }

  /// Logs out on the backend and always clears local cookies and auth state.
  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } catch (_) {
      // Network failure must not leave the app appearing authenticated.
    } finally {
      await _clearState();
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
      // Bootstrap branding is optional; authentication remains valid unless 401/403.
    }
  }

  Future<void> _clearState() async {
    session.value = null;
    restaurant.value = null;
    isAuthenticated.value = false;
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _apiService.onUnauthorized = null;
    super.onClose();
  }
}
