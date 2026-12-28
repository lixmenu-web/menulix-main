import 'dart:async';

import 'package:get/get.dart';

import '../theme/app_constants.dart';
import '../views/app_routes.dart';
import 'session_viewmodel.dart';

/// ViewModel for the Splash screen.
///
/// Owns the 5-second navigation timer and smooth progress state while
/// restoring Firebase auth state and checking backend authorization.
class SplashViewModel extends GetxController {
  final RxDouble progress = 0.0.obs;

  Timer? _navigationTimer;
  Timer? _progressTimer;
  int _elapsedMs = 0;

  @override
  void onReady() {
    super.onReady();
    _startSplashSequence();
    _restoreSessionInBackground();
  }

  void _restoreSessionInBackground() {
    if (Get.isRegistered<SessionViewModel>()) {
      unawaited(Get.find<SessionViewModel>().restoreSession());
    }
  }

  void _startSplashSequence() {
    final totalMs = AppConstants.splashDuration.inMilliseconds;
    final tickMs = AppConstants.splashTickInterval.inMilliseconds;

    _progressTimer = Timer.periodic(AppConstants.splashTickInterval, (timer) {
      _elapsedMs += tickMs;
      final nextProgress = (_elapsedMs / totalMs).clamp(0.0, 1.0);
      progress.value = nextProgress;

      if (_elapsedMs >= totalMs) {
        timer.cancel();
      }
    });

    _navigationTimer = Timer(AppConstants.splashDuration, _navigateToLogin);
  }

  void _navigateToLogin() {
    _cancelTimers();
    progress.value = 1.0;
    Get.offNamed<void>(AppRoutes.login);
  }

  void _cancelTimers() {
    _progressTimer?.cancel();
    _progressTimer = null;
    _navigationTimer?.cancel();
    _navigationTimer = null;
  }

  @override
  void onClose() {
    _cancelTimers();
    super.onClose();
  }
}
