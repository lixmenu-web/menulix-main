import 'package:get/get.dart';

import '../services/api_service.dart';
import '../services/auth_repository.dart';

/// Registers app-wide dependencies before the initial route is mounted.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiService>(() => ApiService(), fenix: true);
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(Get.find<ApiService>()),
      fenix: true,
    );
  }
}
