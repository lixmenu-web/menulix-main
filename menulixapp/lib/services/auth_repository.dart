import '../models/admin_session_model.dart';
import '../models/auth_user_model.dart';
import '../models/restaurant_model.dart';
import '../theme/app_constants.dart';
import 'api_service.dart';
import 'firebase_auth_client.dart';

/// Contract for Firebase authentication and backend restaurant authorization.
abstract class AuthRepository {
  AuthUserModel? get currentUser;
  Stream<AuthUserModel?> get authStateChanges;

  Future<AuthUserModel> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  });

  Future<AuthUserModel> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthUserModel> signInWithGoogle();

  Future<void> sendEmailVerification();

  Future<void> sendPasswordResetEmail(String email);

  Future<AuthUserModel?> reloadCurrentUser();

  Future<String?> getIdToken({bool forceRefresh = false});

  Future<AdminSessionModel> verifyBackendAuthorization({
    bool forceRefreshToken = false,
  });

  Future<RestaurantModel?> fetchBootstrapRestaurant(String slug);

  Future<void> signOut();
}

/// Production implementation combining Firebase Auth and Menulix REST APIs.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required FirebaseAuthClient firebaseAuthClient,
    required ApiService apiService,
  })  : _firebaseAuthClient = firebaseAuthClient,
        _apiService = apiService;

  final FirebaseAuthClient _firebaseAuthClient;
  final ApiService _apiService;

  @override
  AuthUserModel? get currentUser => _firebaseAuthClient.currentUser;

  @override
  Stream<AuthUserModel?> get authStateChanges =>
      _firebaseAuthClient.authStateChanges;

  @override
  Future<AuthUserModel> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _firebaseAuthClient.registerWithEmail(
      fullName: fullName,
      email: email,
      password: password,
    );
  }

  @override
  Future<AuthUserModel> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _firebaseAuthClient.signInWithEmail(
      email: email,
      password: password,
    );
  }

  @override
  Future<AuthUserModel> signInWithGoogle() {
    return _firebaseAuthClient.signInWithGoogle();
  }

  @override
  Future<void> sendEmailVerification() {
    return _firebaseAuthClient.sendEmailVerification();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _firebaseAuthClient.sendPasswordResetEmail(email);
  }

  @override
  Future<AuthUserModel?> reloadCurrentUser() {
    return _firebaseAuthClient.reloadCurrentUser();
  }

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) {
    return _firebaseAuthClient.getIdToken(forceRefresh: forceRefresh);
  }

  @override
  Future<AdminSessionModel> verifyBackendAuthorization({
    bool forceRefreshToken = false,
  }) async {
    final token = await getIdToken(forceRefresh: forceRefreshToken);
    if (token == null || token.isEmpty) {
      throw const ApiException(
        message: 'Not signed in.',
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }

    final json = await _apiService.getJson(
      AppConstants.apiAdminCheckSession,
      bearerToken: token,
      notifyUnauthorized: false,
    );
    return AdminSessionModel.fromJson(json);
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
  Future<void> signOut() {
    return _firebaseAuthClient.signOut();
  }
}
