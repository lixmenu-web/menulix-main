import 'package:get/get.dart';

import '../services/admin_repository.dart';
import '../services/api_service.dart';
import '../view_models/dashboard_viewmodel.dart';
import '../view_models/session_viewmodel.dart';

/// Lazily registers [AdminRepository] and [DashboardViewModel] for Phase 2 routes.
class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AdminRepository>()) {
      Get.lazyPut<AdminRepository>(
        () => AdminRepositoryImpl(apiService: Get.find<ApiService>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<DashboardViewModel>()) {
      Get.lazyPut<DashboardViewModel>(
        () => DashboardViewModel(
          adminRepository: Get.find<AdminRepository>(),
          sessionViewModel: Get.find<SessionViewModel>(),
        ),
        fenix: true,
      );
    }
  }
}
