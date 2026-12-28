import '../localizations/app_strings.dart';
import '../models/admin_session_model.dart';
import '../models/login_request_model.dart';
import '../models/login_response_model.dart';
import '../models/restaurant_model.dart';
import '../theme/app_constants.dart';
import 'api_service.dart';

/// Contract for restaurant admin authentication and session operations.
abstract class AuthRepository {
  Future<LoginResponseModel> login(LoginRequestModel request);
  Future<AdminSessionModel?> checkSession();
  Future<RestaurantModel?> fetchBootstrapRestaurant(String slug);
  Future<void> logout();
  Future<void> clearLocalSession();
  Future<bool> hasStoredSessionCookie();
}

/// Production implementation backed by the deployed Next.js APIs.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._apiService);

  final ApiService _apiService;

  @override
  Future<LoginResponseModel> login(LoginRequestModel request) async {
    final json = await _apiService.postJson(
      AppConstants.apiAdminLogin,
      body: request.toJson(),
      notifyUnauthorized: false,
    );

    final LoginResponseModel parsed;
    try {
      parsed = LoginResponseModel.fromJson(json);
    } on FormatException {
      throw const ApiException(
        message: AppStrings.invalidResponseError,
        statusCode: 200,
      );
    }

    // Do not treat the JSON response alone as proof of authentication.
    final hasCookie = await _apiService.hasSessionCookie();
    if (!hasCookie) {
      throw const ApiException(
        message: AppStrings.missingSessionCookieError,
        statusCode: 401,
      );
    }

    return parsed;
  }

  @override
  Future<AdminSessionModel?> checkSession() async {
    final hasCookie = await _apiService.hasSessionCookie();
    if (!hasCookie) return null;

    try {
      final json = await _apiService.getJson(
        AppConstants.apiAdminCheckSession,
        notifyUnauthorized: false,
      );
      return AdminSessionModel.fromJson(json);
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _apiService.clearSessionCookies();
        return null;
      }
      rethrow;
    } on FormatException {
      await _apiService.clearSessionCookies();
      return null;
    }
  }

  @override
  Future<RestaurantModel?> fetchBootstrapRestaurant(String slug) async {
    final json = await _apiService.getJson(
      AppConstants.apiAdminBootstrap(slug),
      notifyUnauthorized: true,
    );

    final restaurantJson = json['restaurant'];
    if (restaurantJson is! Map<String, dynamic>) {
      return null;
    }
    return RestaurantModel.fromJson(restaurantJson);
  }

  @override
  Future<void> logout() async {
    try {
      await _apiService.postJson(
        AppConstants.apiAdminLogout,
        notifyUnauthorized: false,
      );
    } finally {
      // Always clear local session cookies even if the network request fails.
      await _apiService.clearSessionCookies();
    }
  }

  @override
  Future<void> clearLocalSession() => _apiService.clearSessionCookies();

  @override
  Future<bool> hasStoredSessionCookie() => _apiService.hasSessionCookie();
}
