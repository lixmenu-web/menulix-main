import 'package:get/get.dart';

import '../services/api_config.dart';
import '../services/api_service.dart';
import '../services/auth_repository.dart';
import '../services/firebase_auth_client.dart';
import '../services/preferences_service.dart';
import 'app_settings_controller.dart';
import 'session_viewmodel.dart';

/// Registers app-wide dependencies before the initial route is mounted.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<PreferencesService>()) {
      Get.put<PreferencesService>(PreferencesService(), permanent: true);
    }
    if (!Get.isRegistered<AppSettingsController>()) {
      Get.put<AppSettingsController>(
        AppSettingsController(
          preferencesService: Get.find<PreferencesService>(),
        ),
        permanent: true,
      );
    }
    if (!Get.isRegistered<ApiConfig>()) {
      Get.lazyPut<ApiConfig>(() => ApiConfig(), fenix: true);
    }
    if (!Get.isRegistered<FirebaseAuthClient>()) {
      Get.lazyPut<FirebaseAuthClient>(
        () => DefaultFirebaseAuthClient(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<ApiService>()) {
      Get.lazyPut<ApiService>(
        () => ApiService(config: Get.find<ApiConfig>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(
        () => AuthRepositoryImpl(
          firebaseAuthClient: Get.find<FirebaseAuthClient>(),
          apiService: Get.find<ApiService>(),
        ),
        fenix: true,
      );
    }
    if (!Get.isRegistered<SessionViewModel>()) {
      Get.put<SessionViewModel>(
        SessionViewModel(
          authRepository: Get.find<AuthRepository>(),
          apiService: Get.find<ApiService>(),
        ),
        permanent: true,
      );
    }
  }
}
