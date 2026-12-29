import 'package:get/get.dart';

import 'session_viewmodel.dart';
import 'splash_viewmodel.dart';

/// Registers dependencies scoped to the Splash screen.
class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashViewModel>(
      () => SplashViewModel(
        sessionViewModel: Get.isRegistered<SessionViewModel>()
            ? Get.find<SessionViewModel>()
            : null,
      ),
    );
  }
}
