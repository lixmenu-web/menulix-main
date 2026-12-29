import '../models/admin_session_model.dart';
import '../models/admin_statistics_model.dart';
import '../models/restaurant_model.dart';
import 'api_service.dart';

/// Result returned by `POST /api/admin/register-restaurant`.
class RestaurantRegistrationResult {
  const RestaurantRegistrationResult({
    required this.restaurant,
    required this.session,
    this.alreadyRegistered = false,
  });

  final RestaurantModel restaurant;
  final AdminSessionModel session;
  final bool alreadyRegistered;
}

/// Repository wrapping existing read/update/onboarding admin endpoints.
abstract class AdminRepository {
  Future<RestaurantModel> fetchRestaurantBootstrap(String slug);
  Future<AdminStatisticsModel> fetchStatistics();
  Future<RestaurantModel> fetchSettings();
  Future<RestaurantRegistrationResult> registerRestaurant({
    required String nameEn,
    String? phoneNumber,
  });
  Future<RestaurantModel> updateRestaurantSettings({
    required String nameEn,
    String? phoneNumber,
  });
}

class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl({required ApiService apiService})
      : _apiService = apiService;

  final ApiService _apiService;

  @override
  Future<RestaurantModel> fetchRestaurantBootstrap(String slug) async {
    final json = await _apiService.getJson('/api/$slug/admin/bootstrap');
    final restaurantJson = json['restaurant'] as Map<String, dynamic>? ??
        json['settings'] as Map<String, dynamic>? ??
        json;
    return RestaurantModel.fromJson(restaurantJson);
  }

  @override
  Future<AdminStatisticsModel> fetchStatistics() async {
    final json = await _apiService.getJson('/api/admin/statistics');
    return AdminStatisticsModel.fromJson(json);
  }

  @override
  Future<RestaurantModel> fetchSettings() async {
    final json = await _apiService.getJson('/api/admin/settings');
    final settingsJson = json['settings'] as Map<String, dynamic>? ?? json;
    return RestaurantModel.fromJson(settingsJson);
  }

  @override
  Future<RestaurantRegistrationResult> registerRestaurant({
    required String nameEn,
    String? phoneNumber,
  }) async {
    final body = <String, dynamic>{
      'nameEn': nameEn.trim(),
    };
    if (phoneNumber != null && phoneNumber.trim().isNotEmpty) {
      body['phoneNumber'] = phoneNumber.trim();
    }

    final json = await _apiService.postJson(
      '/api/admin/register-restaurant',
      body: body,
      notifyUnauthorized: false,
    );
    final restaurantJson = json['restaurant'] as Map<String, dynamic>? ?? json;
    final sessionJson = json['session'] as Map<String, dynamic>?;
    if (sessionJson == null) {
      throw const FormatException(
        'Missing session payload in register-restaurant response.',
      );
    }

    return RestaurantRegistrationResult(
      restaurant: RestaurantModel.fromJson(restaurantJson),
      session: AdminSessionModel.fromJson(sessionJson),
      alreadyRegistered: json['error'] == 'RESTAURANT_ALREADY_REGISTERED',
    );
  }

  @override
  Future<RestaurantModel> updateRestaurantSettings({
    required String nameEn,
    String? phoneNumber,
  }) async {
    final body = <String, dynamic>{
      'nameEn': nameEn.trim(),
    };
    if (phoneNumber != null) {
      body['phoneNumber'] =
          phoneNumber.trim().isEmpty ? null : phoneNumber.trim();
    }
    final json = await _apiService.putJson('/api/admin/settings', body: body);
    final settingsJson = json['settings'] as Map<String, dynamic>? ?? json;
    return RestaurantModel.fromJson(settingsJson);
  }
}
