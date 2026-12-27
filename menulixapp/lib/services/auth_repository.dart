import '../models/login_request_model.dart';
import '../models/login_response_model.dart';
import '../models/restaurant_model.dart';
import 'api_service.dart';

/// Contract for restaurant admin authentication operations.
abstract class AuthRepository {
  Future<LoginResponseModel> login(LoginRequestModel request);
  Future<RestaurantModel?> fetchRestaurantBySlug(String slug);
}

/// Phase 01 stub implementation of [AuthRepository].
///
/// Backend integration (`POST /api/admin/login` and `GET /data/restaurant?slug=`)
/// will be implemented in Phase 02 without changing the ViewModel contract.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._apiService);

  // Retained for Phase 02 API integration.
  // ignore: unused_field
  final ApiService _apiService;

  @override
  Future<LoginResponseModel> login(LoginRequestModel request) {
    throw UnimplementedError(
      'Backend authentication will be implemented in Phase 02.',
    );
  }

  @override
  Future<RestaurantModel?> fetchRestaurantBySlug(String slug) async {
    return null;
  }
}
