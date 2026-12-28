import 'package:get/get.dart';

import '../services/api_config.dart';
import '../services/api_service.dart';
import '../services/auth_repository.dart';
import '../services/cookie_store.dart';
import 'session_viewmodel.dart';

/// Registers app-wide dependencies before the initial route is mounted.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiConfig>(() => ApiConfig(), fenix: true);
    Get.lazyPut<KeyValueStore>(() => SecureKeyValueStore(), fenix: true);
    Get.lazyPut<CookieStore>(
      () => CookieStore(storage: Get.find<KeyValueStore>()),
      fenix: true,
    );
    Get.lazyPut<ApiService>(
      () => ApiService(
        config: Get.find<ApiConfig>(),
        cookieStore: Get.find<CookieStore>(),
      ),
      fenix: true,
    );
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(Get.find<ApiService>()),
      fenix: true,
    );
    Get.put<SessionViewModel>(
      SessionViewModel(
        authRepository: Get.find<AuthRepository>(),
        apiService: Get.find<ApiService>(),
      ),
      permanent: true,
    );
  }
}
