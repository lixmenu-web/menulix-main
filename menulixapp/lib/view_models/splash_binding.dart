import 'package:get/get.dart';

import 'splash_viewmodel.dart';

/// Registers dependencies scoped to the Splash screen.
class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashViewModel>(() => SplashViewModel());
  }
}
