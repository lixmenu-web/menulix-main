import 'package:get/get.dart';

import '../services/auth_repository.dart';
import 'login_viewmodel.dart';
import 'session_viewmodel.dart';

/// Registers dependencies scoped to the Authentication flow.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginViewModel>(
      () => LoginViewModel(
        authRepository: Get.find<AuthRepository>(),
        sessionViewModel: Get.find<SessionViewModel>(),
      ),
    );
  }
}
