import '../models/admin_statistics_model.dart';
import '../models/restaurant_model.dart';
import 'api_service.dart';

/// Repository wrapping existing read/update admin endpoints used in Phase 2.
abstract class AdminRepository {
  Future<RestaurantModel> fetchRestaurantBootstrap(String slug);
  Future<AdminStatisticsModel> fetchStatistics();
  Future<RestaurantModel> fetchSettings();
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
