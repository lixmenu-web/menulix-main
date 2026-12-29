import 'package:get/get.dart';

import '../view_models/auth_binding.dart';
import '../view_models/dashboard_binding.dart';
import '../view_models/splash_binding.dart';
import 'analytics_view.dart';
import 'app_routes.dart';
import 'check_your_email_view.dart';
import 'forgot_password_view.dart';
import 'login_view.dart';
import 'owner_dashboard_view.dart';
import 'qr_code_view.dart';
import 'register_view.dart';
import 'restaurant_registration_view.dart';
import 'splash_view.dart';

/// Centralized GetX page and route configuration.
abstract final class AppPages {
  static const String initial = AppRoutes.splash;

  static final List<GetPage<dynamic>> pages = [
    GetPage<dynamic>(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage<dynamic>(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage<dynamic>(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: AuthBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 280),
    ),
    GetPage<dynamic>(
      name: AppRoutes.checkYourEmail,
      page: () => const CheckYourEmailView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 280),
    ),
    GetPage<dynamic>(
      name: AppRoutes.restaurantRegistration,
      page: () => const RestaurantRegistrationView(),
      binding: DashboardBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 280),
    ),
    GetPage<dynamic>(
      name: AppRoutes.dashboard,
      page: () => const OwnerDashboardView(),
      binding: DashboardBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage<dynamic>(
      name: AppRoutes.qrCode,
      page: () => const QrCodeView(),
      binding: DashboardBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 280),
    ),
    GetPage<dynamic>(
      name: AppRoutes.analytics,
      page: () => const AnalyticsView(),
      binding: DashboardBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 280),
    ),
  ];
}
